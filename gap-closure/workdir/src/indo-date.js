// indo-date.js - format tanggal YYYY-MM-DD ke teks Indonesia.
// Kontrak: formatIndoDate("2026-10-01") -> "1 Oktober 2026".
// Validasi ketat: format + tanggal kalender yang nyata.

const BULAN = [
  "Januari",
  "Februari",
  "Maret",
  "April",
  "Mei",
  "Juni",
  "Juli",
  "Agustus",
  "September",
  "Oktober",
  "November",
  "Desember",
];

export function formatIndoDate(isoDate) {
  if (typeof isoDate !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(isoDate)) {
    throw new Error("date must be YYYY-MM-DD");
  }
  const year = Number(isoDate.slice(0, 4));
  const month = Number(isoDate.slice(5, 7));
  const day = Number(isoDate.slice(8, 10));
  if (month < 1 || month > 12) {
    throw new Error("invalid month in date: " + isoDate);
  }
  const d = new Date(Date.UTC(year, month - 1, day));
  if (
    d.getUTCFullYear() !== year ||
    d.getUTCMonth() !== month - 1 ||
    d.getUTCDate() !== day
  ) {
    throw new Error("invalid calendar date: " + isoDate);
  }
  return `${day} ${BULAN[month - 1]} ${year}`;
}
