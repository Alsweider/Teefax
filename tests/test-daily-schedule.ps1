param(
    [string]$Compiler = 'g++',
    [string]$Source = (Join-Path $PSScriptRoot '..\main.cpp')
)
$ErrorActionPreference = 'Stop'

# Testet die Originalfunktion mit fester Uhrzeit, ohne die Windows-Uhr oder Zeitzone zu ändern.
$text = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Source).Path)
$match = [regex]::Match($text, '(?ms)^chrono::system_clock::time_point nextDailyTarget\(.*?^\}')
if (!$match.Success -or !$match.Value.Contains('auto now = system_clock::now();')) {
    throw 'The daily scheduler or its clock expression changed; update the test.'
}
$function = $match.Value.Replace('auto now = system_clock::now();', 'auto now = testNow;')
$harness = @'
#include <chrono>
#include <cstdlib>
#include <ctime>
#include <iomanip>
#include <iostream>
#include <tuple>
#include <vector>
using namespace std;
using TP = chrono::system_clock::time_point;
using Times = vector<tuple<int, int, int>>;
static TP testNow;

@SCHEDULER@

static TP stamp(int month, int day, int hour, int minute) {
    tm value{};
    value.tm_year = 126;
    value.tm_mon = month - 1;
    value.tm_mday = day;
    value.tm_hour = hour;
    value.tm_min = minute;
    value.tm_isdst = -1;
    return chrono::system_clock::from_time_t(mktime(&value));
}

static tm local(TP when) {
    auto t = chrono::system_clock::to_time_t(when);
    tm value{};
    localtime_s(&value, &t);
    return value;
}

static bool check(const char* label, TP now, const Times& alarms, TP expected) {
    testNow = now;
    auto actual = local(nextDailyTarget(alarms));
    auto wanted = local(expected);
    const bool ok = actual.tm_year == wanted.tm_year && actual.tm_yday == wanted.tm_yday &&
                    actual.tm_hour == wanted.tm_hour && actual.tm_min == wanted.tm_min &&
                    actual.tm_sec == wanted.tm_sec;
    cout << (ok ? "PASS " : "FAIL ") << label << ": " << put_time(&actual, "%Y-%m-%d %H:%M:%S")
         << " (expected " << put_time(&wanted, "%Y-%m-%d %H:%M:%S") << ")\n";
    return ok;
}

int main() {
    // Gilt nur für den Testprozess. Je nach CRT-Version kann die Zeitumstellung im März oder April liegen.
    if (_putenv_s("TZ", "PST8PDT") != 0) return 2;
    _tzset();
    int gapMonth = 0, gapDay = 0;
    for (int month : {3, 4}) {
        for (int day = 1; day <= 31; ++day) {
            const auto time = local(stamp(month, day, 2, 30));
            if (time.tm_mon == month - 1 && time.tm_mday == day && time.tm_hour != 2) {
                gapMonth = month;
                gapDay = day;
                break;
            }
        }
        if (gapMonth != 0) break;
    }
    if (gapMonth == 0) {
        cerr << "The CRT did not expose a spring DST gap; the regression was not tested.\n";
        return 2;
    }

    bool ok = true;
    ok &= check("after spring gap, tomorrow keeps 02:30", stamp(gapMonth, gapDay, 12, 0), {{2,30,0}},
                stamp(gapMonth, gapDay + 1, 2, 30));
    ok &= check("spring-gap scheduling on the same day is unchanged", stamp(gapMonth, gapDay, 0, 0), {{2,30,0}},
                stamp(gapMonth, gapDay, 2, 30));
    ok &= check("midnight across month boundary", stamp(4,30,23,59), {{0,0,0}}, stamp(5,1,0,0));
    ok &= check("after midnight, still today", stamp(5,1,0,1), {{0,2,0}}, stamp(5,1,0,2));
    ok &= check("earliest future time wins", stamp(5,1,12,1), {{19,0,0},{9,0,0},{15,0,0}}, stamp(5,1,15,0));
    return ok ? 0 : 1;
}
'@
$dir = Join-Path ([IO.Path]::GetTempPath()) ('teefax-daily-regression-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$cpp = Join-Path $dir 'check.cpp'
$exe = Join-Path $dir 'check.exe'
[IO.File]::WriteAllText($cpp, $harness.Replace('@SCHEDULER@', $function))
& $Compiler -std=c++17 -O0 -static $cpp -o $exe
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $exe
exit $LASTEXITCODE