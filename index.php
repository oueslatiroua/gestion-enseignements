<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Gestion des Enseignements – ISSAT Sousse</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #f0f2f5; color: #333; }

    header {
      background: linear-gradient(135deg, #1a3c5e, #2d6a9f);
      color: white; padding: 20px 40px;
      display: flex; align-items: center; gap: 20px;
    }
    header h1 { font-size: 1.6rem; }
    header p  { font-size: 0.9rem; opacity: 0.85; }

    nav {
      background: #fff; border-bottom: 3px solid #2d6a9f;
      display: flex; gap: 5px; padding: 0 40px;
    }
    nav a {
      display: block; padding: 14px 20px;
      text-decoration: none; color: #1a3c5e; font-weight: 600;
      border-bottom: 3px solid transparent; margin-bottom: -3px;
      transition: all 0.2s;
    }
    nav a:hover, nav a.active {
      border-bottom-color: #2d6a9f; color: #2d6a9f;
    }

    .container { max-width: 1200px; margin: 30px auto; padding: 0 20px; }

    .cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; margin-bottom: 30px; }
    .card {
      background: #fff; border-radius: 10px; padding: 25px 20px;
      box-shadow: 0 2px 8px rgba(0,0,0,.08); text-align: center;
      border-top: 4px solid #2d6a9f;
    }
    .card .num { font-size: 2.5rem; font-weight: 700; color: #2d6a9f; }
    .card .label { color: #666; font-size: 0.95rem; margin-top: 5px; }

    .section { background: #fff; border-radius: 10px; padding: 25px; box-shadow: 0 2px 8px rgba(0,0,0,.08); margin-bottom: 25px; }
    .section h2 { color: #1a3c5e; font-size: 1.2rem; margin-bottom: 18px; border-left: 4px solid #2d6a9f; padding-left: 12px; }

    table { width: 100%; border-collapse: collapse; font-size: 0.92rem; }
    th { background: #1a3c5e; color: white; padding: 10px 14px; text-align: left; }
    td { padding: 9px 14px; border-bottom: 1px solid #eee; }
    tr:hover td { background: #f5f8fc; }

    .badge {
      display: inline-block; padding: 3px 10px; border-radius: 12px;
      font-size: 0.8rem; font-weight: 600;
    }
    .badge-cm  { background: #dbeafe; color: #1d4ed8; }
    .badge-td  { background: #dcfce7; color: #166534; }
    .badge-tp  { background: #fef3c7; color: #92400e; }
    .badge-perm { background: #f3e8ff; color: #6b21a8; }
    .badge-vac  { background: #fee2e2; color: #991b1b; }

    .form-group { margin-bottom: 16px; }
    .form-group label { display: block; font-weight: 600; margin-bottom: 6px; color: #444; }
    .form-group input, .form-group select {
      width: 100%; padding: 9px 12px; border: 1.5px solid #ddd; border-radius: 6px;
      font-size: 0.95rem; transition: border-color 0.2s;
    }
    .form-group input:focus, .form-group select:focus {
      outline: none; border-color: #2d6a9f;
    }
    .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }

    .btn {
      padding: 10px 24px; border: none; border-radius: 6px; cursor: pointer;
      font-size: 0.95rem; font-weight: 600; transition: all 0.2s;
    }
    .btn-primary { background: #2d6a9f; color: white; }
    .btn-primary:hover { background: #1a3c5e; }
    .btn-danger  { background: #dc2626; color: white; }
    .btn-success { background: #16a34a; color: white; }

    .alert { padding: 12px 18px; border-radius: 6px; margin-bottom: 15px; }
    .alert-success { background: #dcfce7; color: #166534; border: 1px solid #86efac; }
    .alert-error   { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }

    .planning-grid {
      display: grid;
      grid-template-columns: 80px repeat(6, 1fr);
      gap: 2px; font-size: 0.82rem;
    }
    .pg-header { background: #1a3c5e; color: white; padding: 8px; text-align: center; font-weight: 700; border-radius: 4px; }
    .pg-time   { background: #e2e8f0; padding: 6px 4px; text-align: center; font-weight: 600; border-radius: 4px; }
    .pg-cell   { background: #fff; border: 1px solid #e5e7eb; border-radius: 4px; padding: 6px; min-height: 50px; }
    .pg-seance { border-radius: 4px; padding: 4px 6px; font-size: 0.78rem; }

    #alert-box { display: none; }
    .loader { text-align: center; padding: 20px; color: #666; }
  </style>
</head>
<body>

<header>
  <div>
    <h1>🎓 Gestion des Enseignements Universitaires</h1>
    <p>ISSAT Sousse – Licence Informatique A2 – AU 2025-2026</p>
  </div>
</header>

<nav>
  <a href="#" class="active" onclick="showSection('dashboard')">Tableau de bord</a>
  <a href="#" onclick="showSection('modules')">Modules</a>
  <a href="#" onclick="showSection('planning')">Planning</a>
  <a href="#" onclick="showSection('salles')">Salles</a>
  <a href="#" onclick="showSection('enseignants')">Enseignants</a>
  <a href="#" onclick="showSection('seance-form')">Ajouter séance</a>
</nav>

<div class="container">

  <div id="alert-box" class="alert"></div>

  <!-- ==================== DASHBOARD ==================== -->
  <div id="section-dashboard">
    <div class="cards" id="stats-cards">
      <div class="loader">Chargement des statistiques…</div>
    </div>
  </div>

  <!-- ==================== MODULES ==================== -->
  <div id="section-modules" style="display:none">
    <div class="section">
      <h2>Liste des Modules</h2>
      <div id="modules-table"><div class="loader">Chargement…</div></div>
    </div>
  </div>

  <!-- ==================== PLANNING ==================== -->
  <div id="section-planning" style="display:none">
    <div class="section">
      <h2>Planning hebdomadaire</h2>
      <div class="form-row" style="margin-bottom:18px">
        <div class="form-group">
          <label>Type de recherche</label>
          <select id="planning-type">
            <option value="groupe">Par Groupe</option>
            <option value="enseignant">Par Enseignant</option>
            <option value="salle">Par Salle</option>
          </select>
        </div>
        <div class="form-group">
          <label>Identifiant (code)</label>
          <input type="text" id="planning-code" placeholder="ex: L2INFO-TD1">
        </div>
      </div>
      <button class="btn btn-primary" onclick="loadPlanning()">🔍 Afficher le planning</button>
      <div id="planning-result" style="margin-top:20px"></div>
    </div>
  </div>

  <!-- ==================== SALLES ==================== -->
  <div id="section-salles" style="display:none">
    <div class="section">
      <h2>Disponibilité des salles</h2>
      <div class="form-row" style="margin-bottom:18px">
        <div class="form-group">
          <label>Jour</label>
          <select id="salle-jour">
            <option>LUNDI</option><option>MARDI</option><option>MERCREDI</option>
            <option>JEUDI</option><option>VENDREDI</option><option>SAMEDI</option>
          </select>
        </div>
        <div class="form-group">
          <label>Heure début (HH:MM)</label>
          <input type="text" id="salle-hdeb" placeholder="08:00">
        </div>
        <div class="form-group">
          <label>Heure fin (HH:MM)</label>
          <input type="text" id="salle-hfin" placeholder="09:30">
        </div>
        <div class="form-group">
          <label>&nbsp;</label>
          <button class="btn btn-primary" onclick="loadSallesLibres()" style="width:100%">Voir salles libres</button>
        </div>
      </div>
      <div id="salles-result"></div>
    </div>
    <div class="section">
      <h2>Taux d'occupation des salles</h2>
      <div id="salles-occupation"><div class="loader">Chargement…</div></div>
    </div>
  </div>

  <!-- ==================== ENSEIGNANTS ==================== -->
  <div id="section-enseignants" style="display:none">
    <div class="section">
      <h2>Charge horaire des enseignants</h2>
      <div id="enseignants-table"><div class="loader">Chargement…</div></div>
    </div>
  </div>

  <!-- ==================== AJOUTER SÉANCE ==================== -->
  <div id="section-seance-form" style="display:none">
    <div class="section">
      <h2>Ajouter une nouvelle séance</h2>
      <div class="form-row">
        <div class="form-group">
          <label>Module (ID)</label>
          <input type="number" id="f-module" placeholder="ex: 1">
        </div>
        <div class="form-group">
          <label>Enseignant (ID)</label>
          <input type="number" id="f-enseignant" placeholder="ex: 1">
        </div>
        <div class="form-group">
          <label>Salle (ID)</label>
          <input type="number" id="f-salle" placeholder="ex: 1">
        </div>
        <div class="form-group">
          <label>Groupe (ID)</label>
          <input type="number" id="f-groupe" placeholder="ex: 2">
        </div>
        <div class="form-group">
          <label>Type de séance</label>
          <select id="f-type">
            <option>CM</option><option>TD</option><option>TP</option>
          </select>
        </div>
        <div class="form-group">
          <label>Jour</label>
          <select id="f-jour">
            <option>LUNDI</option><option>MARDI</option><option>MERCREDI</option>
            <option>JEUDI</option><option>VENDREDI</option><option>SAMEDI</option>
          </select>
        </div>
        <div class="form-group">
          <label>Heure début</label>
          <input type="text" id="f-hdeb" placeholder="08:00">
        </div>
        <div class="form-group">
          <label>Heure fin</label>
          <input type="text" id="f-hfin" placeholder="09:30">
        </div>
        <div class="form-group">
          <label>Date début (JJ/MM/AAAA)</label>
          <input type="text" id="f-sdeb" placeholder="15/09/2025">
        </div>
        <div class="form-group">
          <label>Date fin (JJ/MM/AAAA)</label>
          <input type="text" id="f-sfin" placeholder="31/01/2026">
        </div>
      </div>
      <button class="btn btn-success" onclick="ajouterSeance()">✅ Ajouter la séance</button>
    </div>
  </div>

</div><!-- /container -->

<script>
const API = 'api.php';

// ---- Navigation ----
function showSection(name) {
  document.querySelectorAll('[id^="section-"]').forEach(el => el.style.display = 'none');
  document.getElementById('section-' + name).style.display = 'block';
  document.querySelectorAll('nav a').forEach((a,i) => a.classList.remove('active'));
  if (name === 'modules')      loadModules();
  if (name === 'salles')       loadOccupation();
  if (name === 'enseignants')  loadEnseignants();
}

function showAlert(msg, type = 'success') {
  const box = document.getElementById('alert-box');
  box.className = 'alert alert-' + type;
  box.textContent = msg;
  box.style.display = 'block';
  setTimeout(() => box.style.display = 'none', 5000);
}

// ---- Badge helpers ----
function badgeType(t) {
  const cl = {CM:'cm', TD:'td', TP:'tp'}[t] || '';
  return `<span class="badge badge-${cl}">${t}</span>`;
}

// ---- Dashboard ----
async function loadDashboard() {
  const res = await fetch(`${API}?action=stats`);
  const data = await res.json();
  const html = [
    { num: data.nb_modules,     label: 'Modules' },
    { num: data.nb_enseignants, label: 'Enseignants' },
    { num: data.nb_groupes,     label: 'Groupes' },
    { num: data.nb_seances,     label: 'Séances planifiées' },
    { num: data.nb_salles,      label: 'Salles' },
  ].map(c => `<div class="card"><div class="num">${c.num}</div><div class="label">${c.label}</div></div>`).join('');
  document.getElementById('stats-cards').innerHTML = html;
}

// ---- Modules ----
async function loadModules() {
  const res  = await fetch(`${API}?action=modules`);
  const data = await res.json();
  const rows = data.map(m => `
    <tr>
      <td>${m.code_module}</td>
      <td>${m.intitule}</td>
      <td>${m.coefficient}</td>
      <td>${m.vol_total}h (CM:${m.vol_cm} TD:${m.vol_td} TP:${m.vol_tp})</td>
      <td>${m.nom_niveau}</td>
      <td>${m.nom_filiere}</td>
      <td>${m.nb_seances_planifiees}</td>
    </tr>`).join('');
  document.getElementById('modules-table').innerHTML = `
    <table>
      <thead><tr><th>Code</th><th>Intitulé</th><th>Coef.</th><th>Volume horaire</th><th>Niveau</th><th>Filière</th><th>Séances</th></tr></thead>
      <tbody>${rows}</tbody>
    </table>`;
}

// ---- Planning ----
async function loadPlanning() {
  const type = document.getElementById('planning-type').value;
  const code = document.getElementById('planning-code').value.trim();
  if (!code) { showAlert('Veuillez entrer un code.', 'error'); return; }
  const res  = await fetch(`${API}?action=planning&type=${type}&code=${encodeURIComponent(code)}`);
  const data = await res.json();
  if (data.error) { showAlert(data.error, 'error'); return; }
  const jours = ['LUNDI','MARDI','MERCREDI','JEUDI','VENDREDI','SAMEDI'];
  const rows = data.map(s => `
    <tr>
      <td>${s.jour_semaine}</td>
      <td>${s.heure_debut}–${s.heure_fin}</td>
      <td>${badgeType(s.type_seance)}</td>
      <td>${s.code_module}</td>
      <td>${s.module_intitule}</td>
      <td>${s.enseignant || ''}</td>
      <td>${s.code_salle}</td>
      <td>${s.code_groupe || ''}</td>
    </tr>`).join('');
  document.getElementById('planning-result').innerHTML = rows.length
    ? `<table><thead><tr><th>Jour</th><th>Créneau</th><th>Type</th><th>Module</th><th>Intitulé</th><th>Enseignant</th><th>Salle</th><th>Groupe</th></tr></thead><tbody>${rows}</tbody></table>`
    : '<p style="color:#888">Aucune séance trouvée.</p>';
}

// ---- Salles libres ----
async function loadSallesLibres() {
  const jour = document.getElementById('salle-jour').value;
  const hdeb = document.getElementById('salle-hdeb').value;
  const hfin = document.getElementById('salle-hfin').value;
  const res  = await fetch(`${API}?action=salles_libres&jour=${jour}&hdeb=${hdeb}&hfin=${hfin}`);
  const data = await res.json();
  const rows = data.map(s => `<tr><td>${s.code_salle}</td><td>${s.nom_salle}</td><td>${s.type_salle}</td><td>${s.capacite}</td></tr>`).join('');
  document.getElementById('salles-result').innerHTML = `
    <h3 style="margin-bottom:10px">Salles libres le ${jour} de ${hdeb} à ${hfin}</h3>
    <table><thead><tr><th>Code</th><th>Nom</th><th>Type</th><th>Capacité</th></tr></thead><tbody>${rows}</tbody></table>`;
}

async function loadOccupation() {
  const res  = await fetch(`${API}?action=occupation_salles`);
  const data = await res.json();
  const rows = data.map(s => `
    <tr>
      <td>${s.code_salle}</td><td>${s.nom_salle}</td><td>${s.type_salle}</td>
      <td>${s.capacite}</td><td>${s.nb_seances}</td>
      <td><div style="background:#e5e7eb;border-radius:4px;overflow:hidden;height:14px;width:100px">
        <div style="background:#2d6a9f;height:100%;width:${Math.min(s.taux_occupation_pct,100)}%"></div>
      </div> ${s.taux_occupation_pct}%</td>
    </tr>`).join('');
  document.getElementById('salles-occupation').innerHTML = `
    <table><thead><tr><th>Code</th><th>Nom</th><th>Type</th><th>Capacité</th><th>Séances</th><th>Taux</th></tr></thead><tbody>${rows}</tbody></table>`;
}

// ---- Enseignants ----
async function loadEnseignants() {
  const res  = await fetch(`${API}?action=charge_enseignants`);
  const data = await res.json();
  const rows = data.map(e => `
    <tr>
      <td>${e.matricule}</td>
      <td>${e.enseignant}</td>
      <td><span class="badge badge-${e.type_ens === 'PERMANENT' ? 'perm' : 'vac'}">${e.type_ens}</span></td>
      <td>${e.heures_planifiees}h / ${e.quota_horaire}h</td>
      <td>
        <div style="background:#e5e7eb;border-radius:4px;overflow:hidden;height:14px;width:100px">
          <div style="background:${e.taux_charge_pct > 80 ? '#dc2626':'#16a34a'};height:100%;width:${Math.min(e.taux_charge_pct,100)}%"></div>
        </div> ${e.taux_charge_pct}%
      </td>
      <td>${e.heures_restantes}h</td>
    </tr>`).join('');
  document.getElementById('enseignants-table').innerHTML = `
    <table><thead><tr><th>Matricule</th><th>Nom</th><th>Type</th><th>Heures</th><th>Taux charge</th><th>Restant</th></tr></thead><tbody>${rows}</tbody></table>`;
}

// ---- Ajouter séance ----
async function ajouterSeance() {
  const payload = {
    action:       'ajouter_seance',
    id_module:    document.getElementById('f-module').value,
    id_enseignant:document.getElementById('f-enseignant').value,
    id_salle:     document.getElementById('f-salle').value,
    id_groupe:    document.getElementById('f-groupe').value,
    type_seance:  document.getElementById('f-type').value,
    jour:         document.getElementById('f-jour').value,
    hdeb:         document.getElementById('f-hdeb').value,
    hfin:         document.getElementById('f-hfin').value,
    sdeb:         document.getElementById('f-sdeb').value,
    sfin:         document.getElementById('f-sfin').value,
  };
  const res  = await fetch(API, { method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify(payload) });
  const data = await res.json();
  if (data.success) showAlert('✅ Séance ajoutée avec succès !');
  else              showAlert('❌ ' + data.error, 'error');
}

// ---- Init ----
loadDashboard();
</script>
</body>
</html>