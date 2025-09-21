CREATE TABLE IF NOT EXISTS books (
  id SERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  author TEXT,
  stock INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS orders (
  id SERIAL PRIMARY KEY,
  book_id INTEGER NOT NULL REFERENCES books(id),
  qty INTEGER NOT NULL
);

INSERT INTO books (title, author, stock) VALUES ('The Little Prince','Antoine de Saint-Exupéry', 10);
INSERT INTO books (title, author, stock) VALUES ('1984','George Orwell', 5);
