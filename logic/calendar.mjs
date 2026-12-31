// Six weeks starting on Monday. Pure JS, tested in tests/panels.test.mjs. month is 0-11.
export const key = d => `${d.getFullYear()}-${d.getMonth() + 1}-${d.getDate()}`;

export function weeks(year, month) {
    const offset = (new Date(year, month, 1).getDay() + 6) % 7;
    return Array.from({ length: 42 }, (_, i) => {
        const d = new Date(year, month, 1 - offset + i);
        return { day: d.getDate(), inMonth: d.getMonth() === month, key: key(d) };
    });
}
