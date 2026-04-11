import os
import sqlite3
import logging
from datetime import datetime
from flask import Flask, jsonify, request, g
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(levelname)s %(message)s')
logger = logging.getLogger(__name__)

DB_PATH = os.environ.get('DB_PATH', '/data/summitmedia.db')


def get_db():
    if 'db' not in g:
        g.db = sqlite3.connect(DB_PATH)
        g.db.row_factory = sqlite3.Row
        g.db.execute('PRAGMA journal_mode=WAL')
        g.db.execute('PRAGMA foreign_keys=ON')
    return g.db


@app.teardown_appcontext
def close_db(exc):
    db = g.pop('db', None)
    if db:
        db.close()


def init_db():
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    schema_path = os.path.join(os.path.dirname(__file__), '..', 'database', 'schema.sql')
    seed_path = os.path.join(os.path.dirname(__file__), '..', 'database', 'seed.sql')
    with sqlite3.connect(DB_PATH) as conn:
        conn.row_factory = sqlite3.Row
        with open(schema_path) as f:
            conn.executescript(f.read())
        # Only seed if empty
        count = conn.execute('SELECT COUNT(*) FROM assets').fetchone()[0]
        if count == 0 and os.path.exists(seed_path):
            with open(seed_path) as f:
                conn.executescript(f.read())
    logger.info('Database initialised at %s', DB_PATH)


# ---- Health ----
@app.get('/health')
def health():
    return jsonify({'status': 'ok', 'service': 'summitmedia-api', 'timestamp': datetime.utcnow().isoformat()})


# ---- Assets ----
@app.get('/api/assets')
def list_assets():
    db = get_db()
    type_filter = request.args.get('type')
    search = request.args.get('search', '').strip()
    sql = 'SELECT * FROM assets WHERE 1=1'
    params = []
    if type_filter:
        sql += ' AND asset_type = ?'; params.append(type_filter)
    if search:
        sql += ' AND (title LIKE ? OR description LIKE ?)'; params += [f'%{search}%', f'%{search}%']
    sql += ' ORDER BY created_at DESC'
    rows = db.execute(sql, params).fetchall()
    return jsonify([dict(r) for r in rows])


@app.get('/api/assets/<int:asset_id>')
def get_asset(asset_id):
    db = get_db()
    row = db.execute('SELECT * FROM assets WHERE id = ?', [asset_id]).fetchone()
    if not row:
        return jsonify({'error': 'Asset not found'}), 404
    return jsonify(dict(row))


@app.post('/api/assets')
def create_asset():
    db = get_db()
    data = request.get_json()
    required = ['title', 'asset_type', 'file_path']
    for field in required:
        if not data.get(field):
            return jsonify({'error': f'{field} is required'}), 400
    cur = db.execute(
        '''INSERT INTO assets (title, asset_type, file_path, description, project, file_size_mb, status)
           VALUES (?, ?, ?, ?, ?, ?, ?)''',
        [data['title'], data['asset_type'], data['file_path'],
         data.get('description', ''), data.get('project', ''),
         data.get('file_size_mb', 0), data.get('status', 'active')]
    )
    db.commit()
    new = db.execute('SELECT * FROM assets WHERE id = ?', [cur.lastrowid]).fetchone()
    logger.info('Asset created: %s', data['title'])
    return jsonify(dict(new)), 201


@app.put('/api/assets/<int:asset_id>')
def update_asset(asset_id):
    db = get_db()
    data = request.get_json()
    db.execute(
        '''UPDATE assets SET title=?, description=?, project=?, status=?, updated_at=CURRENT_TIMESTAMP
           WHERE id=?''',
        [data.get('title'), data.get('description'), data.get('project'), data.get('status'), asset_id]
    )
    db.commit()
    row = db.execute('SELECT * FROM assets WHERE id = ?', [asset_id]).fetchone()
    return jsonify(dict(row))


@app.delete('/api/assets/<int:asset_id>')
def delete_asset(asset_id):
    db = get_db()
    db.execute('DELETE FROM assets WHERE id = ?', [asset_id])
    db.commit()
    return '', 204


# ---- Projects ----
@app.get('/api/projects')
def list_projects():
    db = get_db()
    rows = db.execute('SELECT * FROM projects ORDER BY name').fetchall()
    return jsonify([dict(r) for r in rows])


@app.post('/api/projects')
def create_project():
    db = get_db()
    data = request.get_json()
    if not data.get('name'):
        return jsonify({'error': 'name is required'}), 400
    cur = db.execute(
        'INSERT INTO projects (name, client, status, deadline) VALUES (?, ?, ?, ?)',
        [data['name'], data.get('client', ''), data.get('status', 'active'), data.get('deadline')]
    )
    db.commit()
    row = db.execute('SELECT * FROM projects WHERE id = ?', [cur.lastrowid]).fetchone()
    return jsonify(dict(row)), 201


# ---- Dashboard Stats ----
@app.get('/api/stats')
def stats():
    db = get_db()
    total_assets = db.execute('SELECT COUNT(*) FROM assets').fetchone()[0]
    by_type = db.execute('SELECT asset_type, COUNT(*) as cnt FROM assets GROUP BY asset_type').fetchall()
    total_projects = db.execute('SELECT COUNT(*) FROM projects').fetchone()[0]
    total_size = db.execute('SELECT COALESCE(SUM(file_size_mb),0) FROM assets').fetchone()[0]
    return jsonify({
        'totalAssets': total_assets,
        'totalProjects': total_projects,
        'totalStorageMB': round(total_size, 2),
        'byType': [dict(r) for r in by_type]
    })


if __name__ == '__main__':
    init_db()
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port, debug=False)
