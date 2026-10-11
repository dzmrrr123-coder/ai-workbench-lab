// slug.js - slug dari judul (independen, tanpa dependensi).
// Kontrak: slugify(string) -> string, lowercase, strip diakritik,
// non-alnum jadi "-", collapse & trim "-".

export function slugify(title) {
  if (typeof title !== "string" || title.trim() === "") {
    throw new Error("title must be a non-empty string");
  }
  const slug = title
    .trim()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
  if (slug === "") {
    throw new Error("title must contain at least one alphanumeric character");
  }
  return slug;
}
