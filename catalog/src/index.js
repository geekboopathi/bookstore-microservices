const express = require('express');
const { Pool } = require('pg');
const bodyParser = require('body-parser');

const app = express();
app.use(bodyParser.json());

const pool = new Pool({
  host: process.env.POSTGRES_HOST || 'postgres',
  user: process.env.POSTGRES_USER || 'bookuser',
  password: process.env.POSTGRES_PASSWORD || 'bookpass',
  database: process.env.POSTGRES_DB || 'bookstore',
  port: 5432
});

app.get('/books', async (req,res) => {
  const { rows } = await pool.query('SELECT * FROM books ORDER BY id');
  res.json(rows);
});

app.post('/books', async (req,res) => {
  const { title, author, stock } = req.body;
  const { rows } = await pool.query('INSERT INTO books (title,author,stock) VALUES ($1,$2,$3) RETURNING *', [title,author,stock||0]);
  res.status(201).json(rows[0]);
});

app.get('/books/:id', async (req,res) => {
  const { rows } = await pool.query('SELECT * FROM books WHERE id=$1', [req.params.id]);
  if(!rows.length) return res.status(404).json({error:'not found'});
  res.json(rows[0]);
});

app.put('/books/:id', async (req,res) => {
  const {title,author,stock} = req.body;
  const { rows } = await pool.query('UPDATE books SET title=$1, author=$2, stock=$3 WHERE id=$4 RETURNING *', [title,author,stock,req.params.id]);
  res.json(rows[0]);
});

app.delete('/books/:id', async (req,res) => {
  await pool.query('DELETE FROM books WHERE id=$1', [req.params.id]);
  res.status(204).send();
});

// small UI
app.get('/ui', (req,res) => {
  res.send(`<!doctype html><html><body><h1>Bookstore UI</h1><div id="app">Loading...</div><script>
    async function load(){
      const books = await fetch('/books').then(r=>r.json());
      document.getElementById('app').innerHTML = '<pre>'+JSON.stringify(books,null,2)+'</pre>';
    }
    load();
  </script></body></html>`);
});

const port = process.env.PORT || 3000;
app.listen(port, ()=>console.log('catalog listening',port));
