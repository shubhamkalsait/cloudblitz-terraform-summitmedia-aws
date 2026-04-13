const API = '/api';

function toast(msg, type = 'success') {
  const el = document.createElement('div');
  el.className = `alert alert-${type} alert-dismissible fade show`;
  el.innerHTML = `${msg}<button type="button" class="btn-close" data-bs-dismiss="alert"></button>`;
  document.getElementById('toast-container').appendChild(el);
  setTimeout(() => el.remove(), 3500);
}

function showPage(name) {
  ['dashboard','assets','projects'].forEach(p => {
    document.getElementById(`page-${p}`).classList.toggle('d-none', p !== name);
  });
  document.querySelectorAll('.sidebar .nav-link').forEach(a => {
    a.classList.toggle('active', a.dataset.page === name);
  });
  if (name === 'dashboard') loadDashboard();
  if (name === 'assets') loadAssets();
  if (name === 'projects') loadProjects();
}

async function loadDashboard() {
  const stats = await fetch(`${API}/stats`).then(r => r.json());
  document.getElementById('stat-cards').innerHTML = [
    { label: 'Total Assets', value: stats.totalAssets, color: '#0d6efd' },
    { label: 'Active Projects', value: stats.totalProjects, color: '#198754' },
    { label: 'Total Storage', value: `${stats.totalStorageMB.toFixed(1)} MB`, color: '#dc3545' },
  ].map(c => `
    <div class="col-md-4">
      <div class="card stat-card" style="border-color:${c.color}">
        <div class="card-body">
          <div style="font-size:32px;font-weight:800;color:${c.color}">${c.value}</div>
          <div class="text-muted">${c.label}</div>
        </div>
      </div>
    </div>`).join('');
  document.getElementById('type-breakdown').innerHTML = stats.byType.map(t =>
    `<span class="type-badge type-${t.asset_type} me-2">${t.asset_type}: ${t.cnt}</span>`
  ).join('');
}

async function loadAssets() {
  const search = document.getElementById('search-input').value;
  const type = document.getElementById('type-filter').value;
  const params = new URLSearchParams();
  if (search) params.append('search', search);
  if (type) params.append('type', type);
  const assets = await fetch(`${API}/assets?${params}`).then(r => r.json());
  const tbody = document.getElementById('assets-tbody');
  tbody.innerHTML = assets.map(a => `
    <tr>
      <td class="fw-semibold">${a.title}</td>
      <td><span class="type-badge type-${a.asset_type}">${a.asset_type}</span></td>
      <td>${a.project || '—'}</td>
      <td>${a.file_size_mb ? a.file_size_mb.toFixed(1) : '—'}</td>
      <td><span class="type-badge status-${a.status}">${a.status}</span></td>
      <td>${a.created_at ? a.created_at.substring(0,10) : '—'}</td>
      <td>
        <button class="btn btn-sm btn-outline-secondary me-1" onclick='openEditAsset(${JSON.stringify(a)})'>Edit</button>
        <button class="btn btn-sm btn-outline-danger" onclick="deleteAsset(${a.id})">Del</button>
      </td>
    </tr>`).join('') || '<tr><td colspan="7" class="text-center py-4 text-muted">No assets found.</td></tr>';
}

async function loadProjects() {
  const projects = await fetch(`${API}/projects`).then(r => r.json());
  const statusColor = { active: 'success', completed: 'secondary', on_hold: 'warning' };
  document.getElementById('projects-grid').innerHTML = projects.map(p => `
    <div class="col-md-4">
      <div class="card h-100">
        <div class="card-body">
          <h6 class="fw-bold">${p.name}</h6>
          <div class="text-muted mb-2">${p.client || 'No client'}</div>
          <span class="badge bg-${statusColor[p.status] || 'secondary'}">${p.status}</span>
          ${p.deadline ? `<div class="text-muted mt-2 small">Deadline: ${p.deadline}</div>` : ''}
        </div>
      </div>
    </div>`).join('') || '<div class="col"><p class="text-muted">No projects found.</p></div>';
}

function openAssetModal() {
  ['asset-id','a-title','a-type','a-path','a-desc','a-project','a-size'].forEach(id => {
    const el = document.getElementById(id);
    if (el) el.value = '';
  });
  document.getElementById('assetModalTitle').textContent = 'Upload Asset';
}

function openEditAsset(a) {
  document.getElementById('asset-id').value = a.id;
  document.getElementById('a-title').value = a.title;
  document.getElementById('a-type').value = a.asset_type;
  document.getElementById('a-path').value = a.file_path;
  document.getElementById('a-desc').value = a.description || '';
  document.getElementById('a-project').value = a.project || '';
  document.getElementById('a-size').value = a.file_size_mb || '';
  document.getElementById('assetModalTitle').textContent = 'Edit Asset';
  new bootstrap.Modal(document.getElementById('assetModal')).show();
}

async function saveAsset() {
  const id = document.getElementById('asset-id').value;
  const data = {
    title: document.getElementById('a-title').value,
    asset_type: document.getElementById('a-type').value,
    file_path: document.getElementById('a-path').value,
    description: document.getElementById('a-desc').value,
    project: document.getElementById('a-project').value,
    file_size_mb: parseFloat(document.getElementById('a-size').value) || 0,
  };
  const url = id ? `${API}/assets/${id}` : `${API}/assets`;
  const method = id ? 'PUT' : 'POST';
  const res = await fetch(url, { method, headers: {'Content-Type':'application/json'}, body: JSON.stringify(data) });
  const result = await res.json();
  if (result.error) { toast(result.error, 'danger'); return; }
  bootstrap.Modal.getInstance(document.getElementById('assetModal')).hide();
  toast(id ? 'Asset updated' : 'Asset created'); loadAssets();
}

async function deleteAsset(id) {
  if (!confirm('Delete this asset?')) return;
  await fetch(`${API}/assets/${id}`, { method: 'DELETE' });
  toast('Asset deleted', 'warning'); loadAssets();
}

async function saveProject() {
  const data = {
    name: document.getElementById('p-name').value,
    client: document.getElementById('p-client').value,
    deadline: document.getElementById('p-deadline').value || null,
    status: document.getElementById('p-status').value,
  };
  const res = await fetch(`${API}/projects`, { method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify(data) });
  const result = await res.json();
  if (result.error) { toast(result.error, 'danger'); return; }
  bootstrap.Modal.getInstance(document.getElementById('projectModal')).hide();
  toast('Project created'); loadProjects();
}

document.querySelectorAll('.sidebar .nav-link').forEach(a => {
  a.addEventListener('click', e => { e.preventDefault(); showPage(a.dataset.page); });
});
document.getElementById('search-input').addEventListener('input', loadAssets);
document.getElementById('type-filter').addEventListener('change', loadAssets);

showPage('dashboard');
