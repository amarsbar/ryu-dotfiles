pragma ComponentBehavior: Bound
import QtQuick

QtObject {
    id: root

    property int year: currentYear
    property int month: 1
    property int day: 1
    readonly property string monthName: monthNames[month - 1] || "Unknown"
    readonly property string dayName: dayNames[weekDay] || "Unknown"
    readonly property int daysInCurrentMonth: getDaysInMonth(month)
    property int weekDay: 0
    property int todayMonth: 1
    property int todayDay: 1

    readonly property int currentYear: 2083
    readonly property int referenceYear: 2026
    readonly property int referenceMonth: 3
    readonly property int referenceDay: 14
    readonly property int referenceWeekday: 2
    readonly property var monthDays: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30]
    readonly property var monthNames: ["baisakh", "jestha", "asar", "shaun", "vadau", "ashoj", "kartik", "mangsir", "poush", "magh", "falgun", "chaitra"]
    readonly property var dayNames: ["aitawar", "somwar", "mangawar", "budhawar", "vihiwar", "sukrawar", "saniwar"]

    Component.onCompleted: setToday()

    function bsToday() {
        const today = new Date();
        const referenceUtc = Date.UTC(referenceYear, referenceMonth, referenceDay);
        const todayUtc = Date.UTC(today.getFullYear(), today.getMonth(), today.getDate());
        const daysDiff = Math.floor((todayUtc - referenceUtc) / 86400000);
        let y = currentYear;
        let m = 1;
        let d = 1 + daysDiff;
        while (d < 1) {
            m--;
            if (m < 1) {
                m = 12;
                y--;
            }
            d += getDaysInMonth(m);
        }
        while (d > getDaysInMonth(m)) {
            d -= getDaysInMonth(m);
            m++;
            if (m > 12) {
                m = 1;
                y++;
            }
        }
        return {
            year: y,
            month: m,
            day: d
        };
    }

    function setToday() {
        const today = bsToday();
        todayMonth = today.month;
        todayDay = today.day;
        year = today.year;
        month = today.month;
        day = today.day;
        updateWeekDay();
    }

    function setYear(newYear) {
        year = newYear;
    }

    function setDate(newYear, newMonth, newDay) {
        if (newMonth < 1 || newMonth > 12)
            return;
        if (newDay < 1 || newDay > getDaysInMonth(newMonth))
            return;
        year = newYear;
        month = newMonth;
        day = newDay;
        updateWeekDay();
    }

    function nextMonth() {
        month = Math.min(12, month + 1);
        day = Math.min(day, getDaysInMonth(month));
        updateWeekDay();
    }

    function previousMonth() {
        month = Math.max(1, month - 1);
        day = Math.min(day, getDaysInMonth(month));
        updateWeekDay();
    }

    function nextDay() {
        day++;
        if (day > getDaysInMonth(month)) {
            day = 1;
            nextMonth();
        }
        updateWeekDay();
    }

    function previousDay() {
        day--;
        if (day < 1) {
            previousMonth();
            day = getDaysInMonth(month);
        }
        updateWeekDay();
    }

    function getDaysInMonth(targetMonth) {
        if (targetMonth < 1 || targetMonth > 12)
            return 30;
        return monthDays[targetMonth - 1];
    }

    function getMonthDays(targetMonth) {
        const days = [];
        if (targetMonth < 1 || targetMonth > 12)
            return days;
        for (let d = 1; d <= getDaysInMonth(targetMonth); d++) {
            const week = weekDayFor(targetMonth, d);
            days.push({
                day: d,
                isToday: isToday(currentYear, targetMonth, d),
                weekDay: week,
                isSaturday: week === 6
            });
        }
        return days;
    }

    function getFirstDayOfMonth(targetMonth) {
        if (targetMonth < 1 || targetMonth > 12)
            return 0;
        let totalDays = 0;
        for (let i = 0; i < targetMonth - 1; i++)
            totalDays += monthDays[i];
        return (referenceWeekday + totalDays) % 7;
    }

    function isValidYear(targetYear) {
        return targetYear === currentYear;
    }

    function isToday(targetYear, targetMonth, targetDay) {
        return targetMonth === todayMonth && targetDay === todayDay;
    }

    function weekDayFor(targetMonth, targetDay) {
        let totalDays = 0;
        for (let i = 0; i < targetMonth - 1; i++)
            totalDays += monthDays[i];
        totalDays += targetDay - 1;
        return (referenceWeekday + totalDays) % 7;
    }

    function updateWeekDay() {
        weekDay = weekDayFor(month, day);
    }
}
