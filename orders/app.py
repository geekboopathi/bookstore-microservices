from flask import Flask, request, jsonify
import os
import requests
import psycopg2

app = Flask(__name__)

DB_HOST = os.getenv('POSTGRES_HOST', 'postgres')
DB_NAME = os.getenv('POSTGRES_DB', 'bookstore')
DB_USER = os.getenv('POSTGRES_USER', 'bookuser')
DB_PASS = os.getenv('POSTGRES_PASSWORD', 'bookpass')
CATALOG_URL = os.getenv('CATALOG_URL', 'http://catalog:3000')

conn = psycopg2.connect(host=DB_HOST, dbname=DB_NAME, user=DB_USER, password=DB_PASS)

@app.route('/orders', methods=['GET'])
def list_orders():
    cur = conn.cursor()
    cur.execute('SELECT id, book_id, qty FROM orders ORDER BY id')
    rows = cur.fetchall()
    return jsonify([{'id':r[0],'book_id':r[1],'qty':r[2]} for r in rows])

@app.route('/orders', methods=['POST'])
def create_order():
    data = request.json
    book_id = data['book_id']
    qty = int(data.get('qty',1))
    # check catalog
    r = requests.get(f"{CATALOG_URL}/books/{book_id}")
    if r.status_code!=200:
        return jsonify({'error':'book not found'}), 404
    book = r.json()
    if book.get('stock',0) < qty:
        return jsonify({'error':'not enough stock'}), 400
    # reduce stock in catalog (simple approach)
    new_stock = book['stock'] - qty
    requests.put(f"{CATALOG_URL}/books/{book_id}", json={"title":book['title'],"author":book['author'],"stock":new_stock})
    cur = conn.cursor()
    cur.execute('INSERT INTO orders (book_id, qty) VALUES (%s,%s) RETURNING id', (book_id,qty))
    id = cur.fetchone()[0]
    conn.commit()
    return jsonify({'id':id,'book_id':book_id,'qty':qty}), 201

if __name__=='__main__':
    app.run(host='0.0.0.0', port=int(os.getenv('PORT', 5000)))
