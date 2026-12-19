param(
    [string]$Compiler = 'g++',
    [string]$Source = (Join-Path $PSScriptRoot '..\main.cpp')
)
$ErrorActionPreference = 'Stop'

# Testet die Originalfunktion mit fester Uhrzeit, ohne die Windows-Uhr oder Zeitzone zu ändern.
$text = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Source).Path)
$match = [regex]::Match($text, '(?ms)^chrono::system_clock::time_point nextDailyTarget\(.*?^\}')
if (!$match.Success -or !$match.Value.Contains('auto now = system_clock::now();')) {
    throw 'Die Berechnung des taeglichen Alarms wurde geaendert. Bitte den Test anpassen.'
}
$function = $match.Value.Replace('auto now = system_clock::now();', 'auto now = testNow;')
$at = [regex]::Match($text, '(?ms)^long long millisecondsUntilTime\(.*?^\}')
$clamp = [regex]::Match($text, '(?ms)^long long clampMs\(.*?^\}')
$limit = [regex]::Match($text, '(?m)^constexpr long long MAX_MS = [^\r\n]+;')
if (!$at.Success -or !$at.Value.Contains('auto now = system_clock::now();') -or !$clamp.Success -or !$limit.Success) {
    throw 'Die Alarmberechnung wurde geaendert. Bitte den Test anpassen.'
}
$atFunction = $at.Value.Replace('auto now = system_clock::now();', 'auto now = testNow;')
$harness = @'
#include <chrono>
#include <cstdlib>
#include <ctime>
#include <iomanip>
#include <iostream>
#include <limits>
#include <tuple>
#include <vector>
using namespace std;
using TP = chrono::system_clock::time_point;
using Times = vector<tuple<int, int, int>>;
static TP testNow;

@LIMIT@
@CLAMP@
@AT@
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
         << " (Soll " << put_time(&wanted, "%Y-%m-%d %H:%M:%S") << ")\n";
    return ok;
}

static bool checkAt(const char* label, TP now, int h, int m, TP expected) {
    testNow = now;
    const auto actual = now + chrono::milliseconds(millisecondsUntilTime(h, m));
    const auto result = local(actual);
    const auto wanted = local(expected);
    const bool ok = actual == expected;
    cout << (ok ? "PASS " : "FAIL ") << label << ": " << put_time(&result, "%Y-%m-%d %H:%M:%S")
         << " (Soll " << put_time(&wanted, "%Y-%m-%d %H:%M:%S") << ")\n";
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
        cerr << "Die Zeitluecke im Fruehjahr konnte nicht nachgewiesen werden.\n";
        return 2;
    }

    // Die Laufzeitbibliothek bestimmt das genaue Datum. Der Folgetag muss 25 Stunden entfernt sein.
    int fallMonth = 0, fallDay = 0;
    for (int month : {9, 10, 11}) {
        for (int day = 1; day <= 31; ++day) {
            if (stamp(month, day, 8, 0) - stamp(month, day - 1, 8, 0) == chrono::hours(25)) {
                fallMonth = month;
                fallDay = day;
                break;
            }
        }
        if (fallMonth != 0) break;
    }
    if (fallMonth == 0 || stamp(gapMonth, gapDay, 8, 0) - stamp(gapMonth, gapDay - 1, 8, 0) != chrono::hours(23)) {
        cerr << "Fruehjahrs- oder Herbstumstellung nicht nachweisbar.\n";
        return 2;
    }

    bool ok = true;
    const auto vorFruehjahr = stamp(gapMonth, gapDay - 1, 12, 0);
    const auto imFruehjahr = stamp(gapMonth, gapDay, 8, 0);
    const auto vorHerbst = stamp(fallMonth, fallDay - 1, 12, 0);
    const auto imHerbst = stamp(fallMonth, fallDay, 8, 0);
    ok &= checkAt("--at: 08:00 nach Umstellung im Fruehjahr", vorFruehjahr, 8, 0, imFruehjahr);
    ok &= checkAt("--at: 08:00 nach Umstellung im Herbst", vorHerbst, 8, 0, imHerbst);
    ok &= checkAt("--at: nach der Zeitluecke morgen wieder 02:30", stamp(gapMonth, gapDay, 12, 0),
                  2, 30, stamp(gapMonth, gapDay + 1, 2, 30));
    ok &= checkAt("--at: Umgang mit Zeitluecke am selben Tag unveraendert", stamp(gapMonth, gapDay, 0, 0),
                  2, 30, stamp(gapMonth, gapDay, 2, 30));
    ok &= checkAt("--at: heute", stamp(5,1,0,1), 0, 2, stamp(5,1,0,2));
    ok &= checkAt("--at: exakt am Ziel, also morgen", stamp(5,1,8,0), 8, 0, stamp(5,2,8,0));
    ok &= checkAt("--at: Mitternacht beim Monatswechsel", stamp(4,30,23,59), 0, 0, stamp(5,1,0,0));
    ok &= checkAt("--at: Mitternacht beim Jahreswechsel", stamp(12,31,23,59), 0, 0, stamp(12,32,0,0));
    ok &= check("--daily: 08:00 nach Umstellung im Fruehjahr", vorFruehjahr, {{8,0,0}}, imFruehjahr);
    ok &= check("--daily: 08:00 nach Umstellung im Herbst", vorHerbst, {{8,0,0}}, imHerbst);
    ok &= check("--daily: nach der Zeitluecke morgen wieder 02:30", stamp(gapMonth, gapDay, 12, 0), {{2,30,0}},
                stamp(gapMonth, gapDay + 1, 2, 30));
    ok &= check("--daily: Umgang mit Zeitluecke am selben Tag unveraendert", stamp(gapMonth, gapDay, 0, 0), {{2,30,0}},
                stamp(gapMonth, gapDay, 2, 30));
    ok &= check("--daily: Mitternacht beim Monatswechsel", stamp(4,30,23,59), {{0,0,0}}, stamp(5,1,0,0));
    ok &= check("--daily: nach Mitternacht, noch heute", stamp(5,1,0,1), {{0,2,0}}, stamp(5,1,0,2));
    ok &= check("--daily: der naechste Alarm gewinnt", stamp(5,1,12,1), {{19,0,0},{9,0,0},{15,0,0}}, stamp(5,1,15,0));
    return ok ? 0 : 1;
}
'@
$dir = Join-Path ([IO.Path]::GetTempPath()) ('teefax-alarm-regression-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$cpp = Join-Path $dir 'check.cpp'
$exe = Join-Path $dir 'check.exe'
[IO.File]::WriteAllText($cpp, $harness.Replace('@SCHEDULER@', $function).Replace('@AT@', $atFunction).Replace('@CLAMP@', $clamp.Value).Replace('@LIMIT@', $limit.Value))
& $Compiler -std=c++17 -O0 -static $cpp -o $exe
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $exe
exit $LASTEXITCODE
