/* SIBD RSUD-POLMAN - static web app (GitHub Pages) */
(() => {
  'use strict';

  // ---------- Utilities ----------
  const $ = (s, r=document) => r.querySelector(s);
  const $$ = (s, r=document) => Array.from(r.querySelectorAll(s));
  const esc = (str) => String(str ?? '').replace(/[&<>"']/g, m => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]));
  const pad2 = (n) => String(n).padStart(2,'0');
  const SHORT_MONTHS = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
  const LONG_MONTHS = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
  const WEEKDAYS = ['Minggu','Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'];
  function formatDate(d){ d=new Date(d); return `${d.getDate()} ${SHORT_MONTHS[d.getMonth()]} ${d.getFullYear()}`; }
  function formatFullDate(d){ d=new Date(d); return `${WEEKDAYS[d.getDay()]}, ${d.getDate()} ${LONG_MONTHS[d.getMonth()]} ${d.getFullYear()}`; }
  function formatDateTime(d){ d=new Date(d); return `${formatDate(d)} \u2022 ${pad2(d.getHours())}.${pad2(d.getMinutes())}`; }
  function timeAgo(d){ d=new Date(d); const diff=Date.now()-d.getTime(); const m=Math.floor(diff/60000); if(m<1) return 'Baru saja'; if(m<60) return `${m} menit lalu`; const h=Math.floor(m/60); if(h<24) return `${h} jam lalu`; const days=Math.floor(h/24); if(days<30) return `${days} hari lalu`; return formatDate(d); }
  function formatNumber(v){ const n=Math.round(Math.abs(Number(v)||0)); const s=String(n).replace(/\B(?=(\d{3})+(?!\d))/g,'.'); return (Number(v)<0?'-':'')+s; }
  function initialsOf(name){ const parts=String(name||'').trim().split(/\s+/).filter(Boolean); if(!parts.length) return '?'; if(parts.length===1) return parts[0][0].toUpperCase(); return (parts[0][0]+parts[parts.length-1][0]).toUpperCase(); }
  function firstNameOf(name){ const parts=String(name||'').trim().split(/\s+/); return parts[0] || name || 'Petugas'; }
  function highlight(text, query){ const t=String(text??''); const q=String(query||'').trim(); if(!q) return esc(t); const i=t.toLowerCase().indexOf(q.toLowerCase()); if(i<0) return esc(t); const end=i+q.length; return esc(t.slice(0,i))+'<mark>'+esc(t.slice(i,end))+'</mark>'+esc(t.slice(end)); }

  const BLOOD_TYPES = ['A+','A-','B+','B-','AB+','AB-','O+','O-'];
  const COMPONENTS = ['PRC','WB','TC','FFP'];
  const COMPONENT_NAMES = {PRC:'Packed Red Cells', WB:'Whole Blood', TC:'Thrombocyte', FFP:'Fresh Frozen Plasma'};
  const ACCOUNTS_KEY = 'sibd.accounts.v1';
  const SESSION_KEY = 'sibd.session.v1';
  const DATA_KEY = 'sibd.data.v1';
  const stockTarget = 40;

  async function sha256Hex(text){
    const enc = new TextEncoder().encode(text);
    const buf = await crypto.subtle.digest('SHA-256', enc);
    return Array.from(new Uint8Array(buf)).map(b=>b.toString(16).padStart(2,'0')).join('');
  }
  async function hashPassword(pw){ return sha256Hex('sibd-rsud-polman::' + String(pw).trim()); }

  function daysAgo(n){ const d=new Date(); d.setDate(d.getDate()-n); d.setHours(9,0,0,0); return d.toISOString().slice(0,10); }
  function minutesAgo(n){ return new Date(Date.now()-n*60000).toISOString(); }
  function hoursAgo(n){ return new Date(Date.now()-n*3600000).toISOString(); }
  function daysTimeAgo(d,h=0){ return new Date(Date.now()-(d*24+h)*3600000).toISOString(); }

  function seedStock(){
    const now = Date.now(); const h=(n)=> new Date(now-n*3600000).toISOString(); const m=(n)=> new Date(now-n*60000).toISOString();
    return [
      {bloodType:'A+', prc:42, wb:12, tc:8,  ffp:16, updatedAt:h(2)},
      {bloodType:'A-', prc:14, wb:4,  tc:2,  ffp:4,  updatedAt:h(4)},
      {bloodType:'B+', prc:36, wb:10, tc:7,  ffp:12, updatedAt:h(1)},
      {bloodType:'B-', prc:7,  wb:2,  tc:1,  ffp:2,  updatedAt:h(6)},
      {bloodType:'AB+',prc:16, wb:5,  tc:3,  ffp:6,  updatedAt:h(3)},
      {bloodType:'AB-',prc:3,  wb:1,  tc:1,  ffp:1,  updatedAt:h(8)},
      {bloodType:'O+', prc:52, wb:14, tc:10, ffp:16, updatedAt:m(40)},
      {bloodType:'O-', prc:10, wb:3,  tc:2,  ffp:3,  updatedAt:new Date(now-(2*3600000+20*60000)).toISOString()},
    ];
  }
  function seedDonors(){
    return [
      {id:'D-001',name:'Ahmad Fauzi',nik:'7602 **** 1245',bloodType:'A+',phone:'0812 4455 1122',city:'Polewali',gender:'Laki-laki',lastDonation:daysAgo(95),totalDonations:8},
      {id:'D-002',name:'Siti Aminah',nik:'7602 **** 0987',bloodType:'O+',phone:'0852 7788 2233',city:'Mandar',gender:'Perempuan',lastDonation:daysAgo(120),totalDonations:12},
      {id:'D-003',name:'Muh. Rizal',nik:'7602 **** 3310',bloodType:'B+',phone:'0813 5566 7788',city:'Polewali',gender:'Laki-laki',lastDonation:daysAgo(40),totalDonations:5},
      {id:'D-004',name:'Andi Saputra',nik:'7602 **** 7711',bloodType:'O-',phone:'0821 9988 1122',city:'Campalagian',gender:'Laki-laki',lastDonation:daysAgo(200),totalDonations:14},
      {id:'D-005',name:'Nurul Hidayah',nik:'7602 **** 4521',bloodType:'AB+',phone:'0857 3344 5566',city:'Polewali',gender:'Perempuan',lastDonation:daysAgo(70),totalDonations:6},
      {id:'D-006',name:'Hasrul',nik:'7602 **** 6120',bloodType:'A-',phone:'0812 1122 9090',city:'Tinambung',gender:'Laki-laki',lastDonation:daysAgo(15),totalDonations:3},
      {id:'D-007',name:'Dewi Lestari',nik:'7602 **** 8802',bloodType:'B-',phone:'0895 6655 4433',city:'Wonomulyo',gender:'Perempuan',lastDonation:daysAgo(100),totalDonations:9},
      {id:'D-008',name:'Fajar Ramadhan',nik:'7602 **** 1134',bloodType:'O+',phone:'0822 3344 8899',city:'Polewali',gender:'Laki-laki',lastDonation:daysAgo(62),totalDonations:7},
      {id:'D-009',name:'Rahmawati',nik:'7602 **** 5567',bloodType:'A+',phone:'0813 2211 7766',city:'Balanipa',gender:'Perempuan',lastDonation:daysAgo(30),totalDonations:11},
      {id:'D-010',name:'Yusuf Hamdani',nik:'7602 **** 9088',bloodType:'AB-',phone:'0851 8899 2233',city:'Mandar',gender:'Laki-laki',lastDonation:daysAgo(150),totalDonations:4},
      {id:'D-011',name:'Indah Permata',nik:'7602 **** 2211',bloodType:'B+',phone:'0896 5544 1100',city:'Polewali',gender:'Perempuan',lastDonation:daysAgo(80),totalDonations:10},
      {id:'D-012',name:'Arman',nik:'7602 **** 7744',bloodType:'O+',phone:'0823 4455 6677',city:'Limboro',gender:'Laki-laki',lastDonation:daysAgo(10),totalDonations:2},
    ];
  }
  function seedRequests(){
    return [
      {code:'REQ-2026-008',patient:'Tn. Ahmad Yusuf',room:'IGD',bloodType:'O+',component:'PRC',bags:3,priority:'Cito',status:'Menunggu',createdAt:minutesAgo(25),note:'Pasien kecelakaan lalu lintas, Hb 6,8 g/dL.'},
      {code:'REQ-2026-007',patient:'Ny. Hasnah',room:'Rawat Inap Melati',bloodType:'A+',component:'WB',bags:2,priority:'Urgent',status:'Diproses',createdAt:hoursAgo(2),note:'Persiapan tindakan operasi.'},
      {code:'REQ-2026-006',patient:'An. Rizky',room:'ICU',bloodType:'B+',component:'TC',bags:1,priority:'Cito',status:'Diproses',createdAt:hoursAgo(3),note:'Trombositopenia, trombosit 18.000/\u00B5L.'},
      {code:'REQ-2026-005',patient:'Ny. Nurmala',room:'Kamar Operasi',bloodType:'O-',component:'PRC',bags:4,priority:'Cito',status:'Menunggu',createdAt:hoursAgo(4),note:'Sectio caesarea dengan perdarahan.'},
      {code:'REQ-2026-004',patient:'Tn. Sudirman',room:'Rawat Inap Anggrek',bloodType:'AB+',component:'FFP',bags:2,priority:'Normal',status:'Terpenuhi',createdAt:daysTimeAgo(1,0),note:''},
      {code:'REQ-2026-003',patient:'Ny. Dewi',room:'IGD',bloodType:'A-',component:'PRC',bags:1,priority:'Urgent',status:'Terpenuhi',createdAt:daysTimeAgo(1,4),note:''},
      {code:'REQ-2026-002',patient:'An. Fahri',room:'NICU',bloodType:'O+',component:'PRC',bags:1,priority:'Cito',status:'Terpenuhi',createdAt:daysTimeAgo(2,0),note:''},
      {code:'REQ-2026-001',patient:'Tn. Basri',room:'Rawat Jalan',bloodType:'B-',component:'WB',bags:1,priority:'Normal',status:'Ditolak',createdAt:daysTimeAgo(3,0),note:''},
    ];
  }
  function seedInfos(){
    return [
      {title:'Jadwal donor keliling Desember 2026',summary:'Unit mobile bank darah hadir di 6 titik di Kabupaten Polewali Mandar.',body:'Unit Mobile Blood Bank RSUD Polewali Mandar akan beroperasi di Kecamatan Polewali (1\u20135 Desember), Campalagian (8\u201310 Desember), dan Wonomulyo (15\u201317 Desember). Pendaftaran dibuka pukul 08.00\u201313.00 WITA. Calon pendonor diimbau membawa KTP dan dalam kondisi sehat.',tag:'Jadwal',date:daysAgo(1)},
      {title:'Stok O\u2212 menipis, donor diutamakan',summary:'Bank Darah membuka layanan donor tambahan untuk golongan O\u2212 akhir pekan ini.',body:'Ketersediaan kantong O\u2212 berada di bawah ambang aman. Bank Darah RSUD Polewali Mandar membuka layanan donor tambahan pada Sabtu dan Minggu pukul 08.00\u201312.00 WITA. Pendonor golongan O\u2212 yang sehat dan berusia 17\u201365 tahun sangat diharapkan hadir.',tag:'Stok',date:daysAgo(2)},
      {title:'SOP penerimaan kantong darah berlaku 1 Januari 2027',summary:'Verifikasi barcode dan uji serologi wajib sebelum distribusi ke ruang perawatan.',body:'Mulai 1 Januari 2027, seluruh kantong darah yang diterima Bank Darah wajib melewati verifikasi barcode, uji golongan darah ulang, dan pemeriksaan serologi. Hasil pemeriksaan diunggah ke SIBD maksimal 2 jam setelah sampel diterima.',tag:'Regulasi',date:daysAgo(4)},
      {title:'Pendaftaran donor sukarela kini lewat SIBD',summary:'Masyarakat dapat mendaftar sebagai pendonor dan memantau riwayat donor secara daring.',body:'Mulai bulan ini, pendaftaran pendonor sukarela dapat dilakukan melalui menu Pendonor di SIBD. Setelah mendaftar, petugas akan menghubungi untuk verifikasi dan penjadwalan donor. Riwayat donor akan tersimpan otomatis pada akun pendonor.',tag:'Layanan',date:daysAgo(6)},
    ];
  }
  // ---------- Persistence ----------
  function loadJSON(key, fallback){ try{ const raw=localStorage.getItem(key); return raw?JSON.parse(raw):fallback; }catch{ return fallback; } }
  function saveJSON(key, val){ localStorage.setItem(key, JSON.stringify(val)); }

  function defaultData(){ return { stock: seedStock(), donors: seedDonors(), requests: seedRequests(), infos: seedInfos() }; }
  function loadData(){
    const d = loadJSON(DATA_KEY, null);
    if(!d || !Array.isArray(d.stock) || !Array.isArray(d.donors) || !Array.isArray(d.requests)) return defaultData();
    return {
      stock: d.stock.length? d.stock : seedStock(),
      donors: d.donors.length? d.donors : seedDonors(),
      requests: d.requests.length? d.requests : seedRequests(),
      infos: Array.isArray(d.infos)&&d.infos.length? d.infos : seedInfos(),
    };
  }
  let DB = loadData();
  function saveData(){ saveJSON(DATA_KEY, DB); }

  function stockTotal(item){ return (+item.prc||0)+(+item.wb||0)+(+item.tc||0)+(+item.ffp||0); }
  function stockStatus(item){ const t=stockTotal(item); if(t<10) return 'Kritis'; if(t<25) return 'Menipis'; return 'Aman'; }
  function statusClass(s){ return s==='Aman'?'green':s==='Menipis'?'amber':'red'; }
  function isEligible(d){ const last=new Date(d.lastDonation); const diff=(Date.now()-last.getTime())/(1000*60*60*24); return diff>=60; }
  function eligibilityLabel(d){ return isEligible(d)?'Siap donor':'Belum siap'; }
  function totalBags(){ return DB.stock.reduce((a,it)=>a+stockTotal(it),0); }
  function safeTypes(){ return DB.stock.filter(i=>stockStatus(i)==='Aman').length; }
  function lowTypes(){ return DB.stock.filter(i=>stockStatus(i)==='Menipis').length; }
  function criticalTypes(){ return DB.stock.filter(i=>stockStatus(i)==='Kritis').length; }
  function eligibleDonorsCount(){ return DB.donors.filter(isEligible).length; }
  function activeRequests(){ return DB.requests.filter(r=>r.status==='Menunggu'||r.status==='Diproses'); }
  function pendingRequests(){ return DB.requests.filter(r=>r.status==='Menunggu'); }
  function citoActive(){ return DB.requests.filter(r=>(r.status==='Menunggu'||r.status==='Diproses') && r.priority==='Cito'); }
  function availableBags(type, comp){ const item=DB.stock.find(s=>s.bloodType===type); return item? (+item[comp.toLowerCase()]||0) : 0; }
  function findStock(type){ return DB.stock.find(s=>s.bloodType===type); }
  function nextRequestCode(){
    let highest=0;
    for(const r of DB.requests){ const parts=String(r.code||'').split('-'); const n=parseInt(parts[parts.length-1],10); if(!isNaN(n)&&n>highest) highest=n; }
    const year=new Date().getFullYear();
    return `REQ-${year}-${String(highest+1).padStart(3,'0')}`;
  }
  // ---------- Auth ----------
  const DEMO_ACCOUNTS_SEED = [
    {id:'demo-admin',name:'dr. Andi Pratama',email:'admin@rsudpolman.go.id',phone:'0812 3456 7890',unit:'Instalasi Bank Darah',role:'Administrator',passwordPlain:'admin123',createdAt:'2026-01-05T00:00:00.000Z'},
    {id:'demo-petugas',name:'Siti Rahmawati',email:'petugas@rsudpolman.go.id',phone:'0852 1122 3344',unit:'Laboratorium',role:'Petugas',passwordPlain:'petugas123',createdAt:'2026-02-12T00:00:00.000Z'},
    {id:'demo-pasien',name:'Muh. Arman',email:'pasien@rsudpolman.go.id',phone:'0813 5566 7788',unit:'Umum',role:'Pasien',passwordPlain:'pasien123',createdAt:'2026-03-10T00:00:00.000Z'},
  ];
  let accounts = [];
  let currentUser = null;

  async function ensureAccounts(){
    let stored = loadJSON(ACCOUNTS_KEY, null);
    if(!Array.isArray(stored)) stored = [];
    const byEmail = new Map(stored.map(a=>[String(a.email||'').toLowerCase(), a]));
    for(const demo of DEMO_ACCOUNTS_SEED){
      const k = demo.email.toLowerCase();
      if(!byEmail.has(k)){
        const passwordHash = await hashPassword(demo.passwordPlain);
        const acc = {id:demo.id,name:demo.name,email:demo.email,phone:demo.phone,unit:demo.unit,role:demo.role,passwordHash,createdAt:demo.createdAt};
        stored.push(acc); byEmail.set(k, acc);
      }
    }
    accounts = stored;
    saveJSON(ACCOUNTS_KEY, accounts);
  }
  function findAccountByEmail(email){ const e=String(email||'').trim().toLowerCase(); return accounts.find(a=>String(a.email||'').toLowerCase()===e) || null; }

  async function login(email, password, remember){
    const acc = findAccountByEmail(email);
    if(!acc) return {ok:false, error:'Akun belum terdaftar. Silakan daftar terlebih dahulu.'};
    const hash = await hashPassword(password);
    if(hash !== acc.passwordHash) return {ok:false, error:'Kata sandi tidak sesuai. Silakan periksa kembali.'};
    currentUser = acc;
    if(remember) localStorage.setItem(SESSION_KEY, acc.email); else localStorage.removeItem(SESSION_KEY);
    return {ok:true, user:acc};
  }
  async function register({name,email,phone,unit,password,role}){
    const normalized = String(email||'').trim().toLowerCase();
    if(findAccountByEmail(normalized)) return {ok:false, error:'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.'};
    const acc = {
      id: 'user-' + Date.now() + '-' + Math.random().toString(36).slice(2,7),
      name: String(name||'').trim(),
      email: normalized,
      phone: String(phone||'').trim(),
      unit: unit || 'Umum',
      role: role || 'Petugas',
      passwordHash: await hashPassword(password),
      createdAt: new Date().toISOString(),
    };
    accounts.push(acc);
    saveJSON(ACCOUNTS_KEY, accounts);
    currentUser = acc;
    localStorage.setItem(SESSION_KEY, acc.email);
    return {ok:true, user:acc};
  }
  function logout(){ currentUser = null; localStorage.removeItem(SESSION_KEY); }
  function restoreSession(){ const email = localStorage.getItem(SESSION_KEY); if(!email) return null; const acc=findAccountByEmail(email); if(acc) currentUser=acc; return currentUser; }
  // ---------- UI state ----------
  const state = {
    page: 'dashboard',
    stockQuery: '',
    stockStatus: 'all', // all|Aman|Menipis|Kritis
    donorQuery: '',
    donorEligible: 'all', // all|eligible|not
    donorBlood: 'all',
    reqQuery: '',
    reqStatus: 'all',
    searchQuery: '',
    searchCat: 'all',
    heroIndex: 0,
    heroTimer: null,
    _heroSlides: [],
  };

  // ---------- Toast / Modal ----------
  function showToast(message, {icon='check'}={}){
    const wrap = $('#toast-wrap');
    const el = document.createElement('div');
    el.className = 'toast';
    const ico = icon==='error'
      ? '<svg class="toast-ico" style="color:#F97066" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/></svg>'
      : icon==='info'
      ? '<svg class="toast-ico" style="color:#84CAFF" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M12 8v4l2.5 2.5M12 16h.01"/></svg>'
      : '<svg class="toast-ico" style="color:#6CE9A6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/></svg>';
    el.innerHTML = ico + `<div class="toast-msg">${esc(message)}</div>`;
    wrap.appendChild(el);
    setTimeout(()=>{ el.classList.add('hide'); el.addEventListener('animationend', ()=>el.remove(), {once:true}); }, 2800);
  }

  function openModal({title, eyebrow='', subtitle='', icon='', body='', footer='', wide=false}){
    $('#modal-title').textContent = title || '';
    const eyebrowEl = $('#modal-eyebrow'); eyebrowEl.style.display = eyebrow ? 'block':'none'; eyebrowEl.textContent = eyebrow;
    const subEl = $('#modal-subtitle'); subEl.style.display = subtitle ? 'block':'none'; subEl.textContent = subtitle;
    const iconEl = $('#modal-icon'); if(icon){ iconEl.style.display='flex'; iconEl.innerHTML = icon; } else { iconEl.style.display='none'; iconEl.innerHTML=''; }
    $('#modal-body').innerHTML = body;
    $('#modal-footer').innerHTML = footer;
    const root = $('#modal-root');
    root.classList.add('show'); root.style.display='flex';
    $('#modal-root .modal-dialog').classList.toggle('wide', !!wide);
    document.body.style.overflow='hidden';
  }
  function closeModal(){
    const root=$('#modal-root'); root.classList.remove('show'); root.style.display='none';
    $('#modal-body').innerHTML=''; $('#modal-footer').innerHTML=''; document.body.style.overflow='';
  }
  function confirmDialog({title, message, confirmLabel='Lanjutkan', cancelLabel='Batal', danger=false}){
    return new Promise(resolve=>{
      openModal({
        title,
        body: `<p style="font-size:13.5px;line-height:1.7;color:var(--ink-soft)">${esc(message)}</p>`,
        footer: `<button class="btn btn-outline" id="confirm-cancel">${esc(cancelLabel)}</button>
                 <button class="btn ${danger?'':'btn-primary'}" id="confirm-ok" style="${danger?'background:var(--red);color:#fff':''}">${esc(confirmLabel)}</button>`,
      });
      $('#confirm-cancel').onclick = ()=>{ closeModal(); resolve(false); };
      $('#confirm-ok').onclick = ()=>{ closeModal(); resolve(true); };
    });
  }

  // ---------- Icons ----------
  const ICO = {
    blood: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 2.69l5.66 5.66a8 8 0 11-11.31 0L12 2.69z"/></svg>',
    drop: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2.69l5.66 5.66a8 8 0 11-11.31 0L12 2.69z"/></svg>',
    people: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75"/></svg>',
    doc: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M14 2H6a2 2 0 00-2 2v16a2 2 0 002 2h12a2 2 0 002-2V8z"/><path d="M14 2v6h6M16 13H8M16 17H8M10 9H8"/></svg>',
    search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>',
    warn: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z"/><path d="M12 9v4M12 17h.01"/></svg>',
    bolt: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M13 2L4 14h7l-1 8 10-12h-7z"/></svg>',
    heart: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20.84 4.61a5.5 5.5 0 00-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 00-7.78 7.78L12 21.23l8.84-8.84a5.5 5.5 0 000-7.78z"/></svg>',
    check: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/></svg>',
    cal: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg>',
    clock: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 3"/></svg>',
    pin: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M21 10c0 7-9 12-9 12S3 17 3 10a9 9 0 0118 0z"/><circle cx="12" cy="10" r="3"/></svg>',
    phone: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M22 16.92v3a2 2 0 01-2.18 2 19.79 19.79 0 01-8.63-3.07A19.5 19.5 0 013.15 10.81 19.79 19.79 0 01.1 2.14 2 2 0 012.09 0h3a2 2 0 012 1.72c.13 1 .37 1.98.72 2.92a2 2 0 01-.45 2.11L6.09 8a16 16 0 006.91 6.91l1.27-1.27a2 2 0 012.11-.45c.94.35 1.92.59 2.92.72A2 2 0 0122 16.92z"/></svg>',
    mail: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 6h16v12H4z"/><path d="M22 6l-10 7L2 6"/></svg>',
    user: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>',
    building: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3 21h18M9 8h1M9 12h1M9 16h1M14 8h1M14 12h1M14 16h1M5 21V5a2 2 0 012-2h10a2 2 0 012 2v16"/></svg>',
    campaign: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3 11v2a1 1 0 001 1h2l3 4V6L6 10H4a1 1 0 00-1 1z"/><path d="M16 9a3 3 0 010 6M19 6a7 7 0 010 12"/></svg>',
    arrow: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M5 12h14M12 5l7 7-7 7"/></svg>',
  };

  function pillStatus(label, kind, {dot=true, icon=''}={}){
    return `<span class="pill-status ${kind} ${dot?'':'no-dot'}">${icon||''}${dot?'<span class="dot"></span>':''}${esc(label)}</span>`;
  }
  function stockPill(status){ return pillStatus(status, statusClass(status)); }
  function requestStatusPill(status){ const m={Menunggu:'amber',Diproses:'blue',Terpenuhi:'green',Ditolak:'red'}; return pillStatus(status, m[status]||'blue'); }
  function priorityPill(priority){ const m={Cito:'red',Urgent:'amber',Normal:'blue'}; const icon = priority==='Cito'?ICO.bolt:''; return pillStatus(priority, m[priority]||'blue',{dot:false, icon}); }
  function avatar(name, sizeClass=''){ return `<div class="avatar ${sizeClass}"><span>${esc(initialsOf(name))}</span></div>`; }
  // ---------- Navigation / shell ----------
  const PAGES = ['dashboard','stock','donors','requests','search'];
  function showApp(){ $('#page-login').style.display='none'; $('#page-register').style.display='none'; $('#page-app').style.display='flex'; }
  function showLogin(){ $('#page-app').style.display='none'; $('#page-register').style.display='none'; $('#page-login').style.display='block'; closeModal(); }
  function showRegister(){ $('#page-login').style.display='none'; $('#page-app').style.display='none'; $('#page-register').style.display='block'; clearRegisterForm(); }

  function go(page, opts={}){
    state.page = page;
    if(opts.stockQuery !== undefined) state.stockQuery = opts.stockQuery;
    if(opts.donorQuery !== undefined) state.donorQuery = opts.donorQuery;
    if(opts.reqQuery !== undefined) state.reqQuery = opts.reqQuery;
    if(opts.searchQuery !== undefined) state.searchQuery = opts.searchQuery;
    PAGES.forEach(p=>{ const el=document.getElementById('view-'+p); if(el) el.style.display=(p===page)?'block':'none'; });
    $$('#main-nav .nav-link').forEach(btn=>btn.classList.toggle('active', btn.dataset.page===page));
    $$('#bottom-nav .bn-item').forEach(btn=>btn.classList.toggle('active', btn.dataset.page===page));
    if(page==='search'){ const pi=$('#page-search-input'); if(pi && pi.value !== state.searchQuery) pi.value=state.searchQuery; renderSearchPage(); }
    if(page==='stock'){ $('#stock-search').value = state.stockQuery; syncStockPills(); renderStock(); }
    if(page==='donors'){ $('#donor-search').value = state.donorQuery; renderDonors(); }
    if(page==='requests'){ $('#request-search').value = state.reqQuery; renderRequests(); }
    if(page==='dashboard') renderDashboard();
    hideSearchPopover(); closeProfileMenu(); window.scrollTo({top:0, behavior:'smooth'});
  }
  function refreshCurrent(){
    renderNavUser(); updateNotifDot();
    if(state.page==='dashboard') renderDashboard();
    if(state.page==='stock') renderStock();
    if(state.page==='donors') renderDonors();
    if(state.page==='requests') renderRequests();
    if(state.page==='search') renderSearchPage();
  }

  function renderNavUser(){
    const name = currentUser ? currentUser.name : 'Pengguna';
    const role = currentUser ? (currentUser.role||'Petugas') : 'Petugas';
    $('#nav-avatar-initials').textContent = initialsOf(name);
    $('#nav-user-name').textContent = firstNameOf(name);
    $('#nav-user-role').textContent = role;
    $('#dd-avatar-initials').textContent = initialsOf(name);
    $('#dd-user-name').textContent = name;
    $('#dd-user-email').textContent = currentUser ? (currentUser.email||'') : '';
  }
  function updateNotifDot(){ const show = (lowTypes()+criticalTypes())>0 || citoActive().length>0; $('#notif-dot').classList.toggle('show', show); }
  function toggleProfileMenu(){ const dd=$('#profile-dropdown'); const open=dd.style.display==='block'; closeAllPopovers(); dd.style.display=open?'none':'block'; $('#profile-trigger').setAttribute('aria-expanded', String(!open)); }
  function closeProfileMenu(){ $('#profile-dropdown').style.display='none'; $('#profile-trigger').setAttribute('aria-expanded','false'); }
  function closeAllPopovers(){ closeProfileMenu(); hideSearchPopover(); }

  function openProfileModal(){
    closeProfileMenu(); if(!currentUser) return; const u=currentUser;
    openModal({
      title:'Profil Saya',
      body: `
        <div class="profile-head">
          <div class="avatar" style="width:52px;height:52px;font-size:17px"><span>${esc(initialsOf(u.name))}</span></div>
          <div>
            <div class="profile-name">${esc(u.name)}</div>
            <div class="profile-role">${pillStatus(u.role||'Petugas','red',{dot:false})}</div>
          </div>
        </div>
        <div class="detail-divider"></div>
        <div class="detail-grid">
          <div class="detail-row"><span class="ico">${ICO.mail}</span><span class="k">Email</span><span class="v">${esc(u.email||'-')}</span></div>
          <div class="detail-row"><span class="ico">${ICO.phone}</span><span class="k">Nomor HP</span><span class="v">${esc(u.phone||'-')}</span></div>
          <div class="detail-row"><span class="ico">${ICO.building}</span><span class="k">Unit kerja</span><span class="v">${esc(u.unit||'-')}</span></div>
          <div class="detail-row"><span class="ico">${ICO.cal}</span><span class="k">Bergabung</span><span class="v">${esc(formatFullDate(u.createdAt||new Date()))}</span></div>
        </div>`,
      footer:`<button class="btn btn-outline" id="profile-close-btn">Tutup</button>`
    });
    $('#profile-close-btn').onclick = closeModal;
  }

  function openNotifModal(){
    closeAllPopovers();
    const critical = DB.stock.filter(s=>stockStatus(s)!=='Aman');
    openModal({
      title:'Notifikasi',
      icon:`<div style="width:40px;height:40px;border-radius:12px;background:var(--primary-soft);color:var(--primary);display:flex;align-items:center;justify-content:center">${ICO.blood}</div>`,
      body: `<div style="display:flex;flex-direction:column;gap:10px">
        <div style="display:flex;gap:12px;align-items:flex-start;padding:10px 0;border-bottom:1px solid var(--border-soft)">
          <div style="width:36px;height:36px;border-radius:10px;background:var(--amber-soft);color:var(--amber);display:flex;align-items:center;justify-content:center;flex:none">${ICO.warn}</div>
          <div style="flex:1"><div style="font-size:13px;font-weight:600;color:var(--ink)">${critical.length} golongan perlu perhatian</div><div style="font-size:12px;color:var(--muted);line-height:1.55;margin-top:2px">${criticalTypes()} kritis &bull; ${lowTypes()} menipis. Segera koordinasikan penambahan stok.</div></div>
          <div style="font-size:10.5px;color:var(--muted);white-space:nowrap">Hari ini</div>
        </div>
        <div style="display:flex;gap:12px;align-items:flex-start;padding:10px 0;border-bottom:1px solid var(--border-soft)">
          <div style="width:36px;height:36px;border-radius:10px;background:var(--red-soft);color:var(--red);display:flex;align-items:center;justify-content:center;flex:none">${ICO.bolt}</div>
          <div style="flex:1"><div style="font-size:13px;font-weight:600;color:var(--ink)">${citoActive().length} permintaan cito aktif</div><div style="font-size:12px;color:var(--muted);line-height:1.55;margin-top:2px">Permintaan prioritas cito menunggu diproses di Bank Darah.</div></div>
          <div style="font-size:10.5px;color:var(--muted);white-space:nowrap">${citoActive().length} aktif</div>
        </div>
        <div style="display:flex;gap:12px;align-items:flex-start;padding:10px 0">
          <div style="width:36px;height:36px;border-radius:10px;background:var(--green-soft);color:var(--green);display:flex;align-items:center;justify-content:center;flex:none">${ICO.people}</div>
          <div style="flex:1"><div style="font-size:13px;font-weight:600;color:var(--ink)">${eligibleDonorsCount()} pendonor siap donor</div><div style="font-size:12px;color:var(--muted);line-height:1.55;margin-top:2px">Pendonor memenuhi masa tunggu 60 hari dan dapat dijadwalkan.</div></div>
          <div style="font-size:10.5px;color:var(--muted);white-space:nowrap">Data demo</div>
        </div>
      </div>`,
      footer:`<button class="btn btn-outline" id="notif-close-btn">Tutup</button>`
    });
    $('#notif-close-btn').onclick = closeModal;
  }
  // ---------- Global search ----------
  function searchAll(query){
    const q = String(query||'').trim().toLowerCase();
    if(!q) return [];
    const out = [];
    for(const s of DB.stock){
      const hay = `${s.bloodType} ${stockStatus(s)} prc wb tc ffp golongan darah stok`.toLowerCase();
      if(hay.includes(q)) out.push({category:'stok', title:`Golongan ${s.bloodType}`, subtitle:`${stockTotal(s)} kantong \u2022 ${stockStatus(s)}`, badge:stockStatus(s), badgeKind:stockStatus(s)==='Aman'?'green':stockStatus(s)==='Menipis'?'amber':'red', payload:{bloodType:s.bloodType}});
    }
    for(const d of DB.donors){
      const hay = `${d.name} ${d.nik} ${d.phone} ${d.city} ${d.bloodType} ${eligibilityLabel(d)} pendonor donor`.toLowerCase();
      if(hay.includes(q)) out.push({category:'pendonor', title:d.name, subtitle:`${d.bloodType} \u2022 ${d.city} \u2022 ${eligibilityLabel(d)}`, badge:d.bloodType, badgeKind:'redsoft', payload:{id:d.id}});
    }
    for(const r of DB.requests){
      const hay = `${r.code} ${r.patient} ${r.room} ${r.bloodType} ${r.component} ${r.status} ${r.priority} permintaan`.toLowerCase();
      if(hay.includes(q)) out.push({category:'permintaan', title:r.code, subtitle:`${r.patient} \u2022 ${r.room}`, badge:r.status, badgeKind:r.status==='Menunggu'?'amber':r.status==='Diproses'?'blue':r.status==='Terpenuhi'?'green':'red', payload:{code:r.code}});
    }
    for(const info of DB.infos){
      const hay = `${info.title} ${info.summary} ${info.tag} informasi pengumuman`.toLowerCase();
      if(hay.includes(q)) out.push({category:'informasi', title:info.title, subtitle:info.summary, badge:info.tag, badgeKind:'redsoft', payload:{title:info.title}});
    }
    out.sort((a,b)=>{ const A=a.title.toLowerCase().startsWith(q)?0:1; const B=b.title.toLowerCase().startsWith(q)?0:1; return A-B || a.title.localeCompare(b.title,'id'); });
    return out;
  }
  function catMeta(cat){
    const m = {
      stok:{label:'Stok Darah', icon:ICO.blood, color:'var(--primary)', bg:'var(--primary-soft)'},
      pendonor:{label:'Pendonor', icon:ICO.people, color:'var(--blue)', bg:'var(--blue-soft)'},
      permintaan:{label:'Permintaan', icon:ICO.doc, color:'var(--amber)', bg:'var(--amber-soft)'},
      informasi:{label:'Informasi', icon:ICO.campaign, color:'var(--green)', bg:'var(--green-soft)'},
    };
    return m[cat] || m.stok;
  }
  function renderSearchPopover(query){
    const pop=$('#search-popover'); const q=String(query||'').trim();
    if(!q){ hideSearchPopover(); return; }
    const results=searchAll(q); const top=results.slice(0,5);
    $('#sp-count').textContent = `${results.length} hasil`;
    if(!top.length){
      $('#sp-results').innerHTML = `<div class="sp-empty">${ICO.search}<span>Tidak ada hasil untuk "<b>${esc(q)}</b>"</span></div>`;
    } else {
      $('#sp-results').innerHTML = top.map((r)=>{ const meta=catMeta(r.category);
        const badgeColor = r.badgeKind==='green'?'var(--green)':r.badgeKind==='amber'?'var(--amber)':r.badgeKind==='blue'?'var(--blue)':r.badgeKind==='red'?'var(--red)':'var(--primary)';
        return `<div class="sp-item" data-sp-cat="${r.category}" data-sp-title="${esc(r.title)}" data-sp-payload='${esc(JSON.stringify(r.payload))}'>
          <div class="sp-item-icon" style="background:${meta.bg};color:${meta.color}">${meta.icon}</div>
          <div class="sp-item-body"><div class="sp-item-title">${highlight(r.title,q)}</div><div class="sp-item-sub">${highlight(r.subtitle,q)}</div></div>
          <div class="sp-item-badge" style="color:${badgeColor}">${esc(r.badge)}</div>
        </div>`; }).join('');
      $$('#sp-results .sp-item').forEach(el=> el.onclick = ()=> openSearchHit({category:el.dataset.spCat, title:el.dataset.spTitle, payload:JSON.parse(el.dataset.spPayload)}));
    }
    pop.style.display='block';
  }
  function hideSearchPopover(){ $('#search-popover').style.display='none'; }
  function handleGlobalSearchInput(){ const v=$('#global-search-input').value; $('#global-search-clear').style.display=v?'flex':'none'; renderSearchPopover(v); }
  function clearGlobalSearch(){ $('#global-search-input').value=''; $('#global-search-clear').style.display='none'; hideSearchPopover(); }
  function submitGlobalSearch(){ const q=$('#global-search-input').value.trim(); state.searchQuery=q; hideSearchPopover(); go('search',{searchQuery:q}); }
  function openSearchHit(hit){
    hideSearchPopover();
    if(hit.category==='stok'){ state.stockQuery=hit.payload.bloodType; go('stock',{stockQuery:hit.payload.bloodType}); }
    else if(hit.category==='pendonor'){ state.donorQuery=hit.title; go('donors',{donorQuery:hit.title}); }
    else if(hit.category==='permintaan'){ state.reqQuery=hit.payload.code; go('requests',{reqQuery:hit.payload.code}); }
    else if(hit.category==='informasi'){ const info=DB.infos.find(i=>i.title===hit.payload.title); if(info) showInfoModal(info); }
  }

  // ---------- Dashboard ----------
  function renderDashboard(){
    const name = currentUser ? firstNameOf(currentUser.name) : 'Petugas';
    $('#dash-greeting').textContent = `Halo, ${name}`;
    $('#dash-date').textContent = formatFullDate(new Date());
    const stats = [
      {icon:ICO.blood, iconColor:'var(--primary)', iconBg:'var(--primary-soft)', label:'Total Stok Kantong', value:formatNumber(totalBags()), footer:`${safeTypes()} golongan aman`},
      {icon:ICO.people, iconColor:'var(--blue)', iconBg:'var(--blue-soft)', label:'Pendonor Siap Donor', value:formatNumber(eligibleDonorsCount()), footer:`dari ${formatNumber(DB.donors.length)} pendonor terdaftar`},
      {icon:ICO.doc, iconColor:'var(--amber)', iconBg:'var(--amber-soft)', label:'Permintaan Aktif', value:formatNumber(activeRequests().length), footer:`${formatNumber(pendingRequests().length)} menunggu diproses`},
      {icon:ICO.warn, iconColor:'var(--red)', iconBg:'var(--red-soft)', label:'Stok Kritis / Menipis', value:`${criticalTypes()} / ${lowTypes()}`, footer:'perlu perhatian segera'},
    ];
    $('#dash-stats').innerHTML = stats.map(s=>`
      <div class="stat-card"><div class="stat-top"><div>
        <div class="stat-label">${esc(s.label)}</div>
        <div class="stat-value">${esc(s.value)}</div>
        <div class="stat-footer">${esc(s.footer)}</div>
      </div><div class="stat-icon" style="background:${s.iconBg};color:${s.iconColor}">${s.icon}</div></div></div>`).join('');
    renderHero(); renderDashStock(); renderDashRequests(); renderDashDonors(); renderDashInfo();
  }

  function renderDashStock(){
    $('#dash-stock-tiles').innerHTML = DB.stock.map(s=>{
      const total=stockTotal(s); const pct=(n)=> Math.max(0, Math.min(100, (n/Math.max(total,1))*100));
      const st=stockStatus(s); const dot=st==='Aman'?'var(--green)':st==='Menipis'?'var(--amber)':'var(--red)';
      return `<div class="stock-tile" data-stock-type="${esc(s.bloodType)}" title="Lihat stok ${esc(s.bloodType)}">
        <div class="stock-tile-top"><div class="stock-tile-type">${esc(s.bloodType)}</div><span class="stock-tile-dot" style="background:${dot}"></span></div>
        <div class="stock-tile-total">${total} kantong</div>
        <div class="stock-tile-bar">
          <span style="width:${pct(s.prc)}%;background:var(--primary)"></span>
          <span style="width:${pct(s.wb)}%;background:var(--amber)"></span>
          <span style="width:${pct(s.tc)}%;background:var(--blue)"></span>
          <span style="width:${pct(s.ffp)}%;background:var(--green)"></span>
        </div></div>`;
    }).join('');
    $$('#dash-stock-tiles .stock-tile').forEach(el=> el.onclick = ()=> go('stock',{stockQuery: el.dataset.stockType}));
  }

  function renderDashRequests(){
    const active = activeRequests().slice().sort((a,b)=> new Date(b.createdAt)-new Date(a.createdAt));
    $('#dash-req-sub').textContent = `${active.length} permintaan perlu ditindak`;
    const top = active.slice(0,4);
    if(!top.length){ $('#dash-requests-list').innerHTML = `<div class="empty-state" style="padding:28px 10px"><div class="empty-icon">${ICO.doc}</div><div class="empty-title" style="font-size:14px">Tidak ada permintaan aktif</div><div class="empty-msg">Semua permintaan sudah ditindaklanjuti.</div></div>`; return; }
    $('#dash-requests-list').innerHTML = top.map(r=>`
      <div class="list-row" data-req="${esc(r.code)}">
        <div class="lr-icon" style="background:var(--amber-soft);color:var(--amber)">${ICO.doc}</div>
        <div class="lr-body"><div class="lr-title">${esc(r.code)} - ${esc(r.bloodType)} ${esc(r.component)}</div><div class="lr-sub">${esc(r.patient)} &bull; ${r.bags} kantong &bull; ${esc(r.priority)} &bull; ${esc(timeAgo(r.createdAt))}</div></div>
        <div class="lr-right">${requestStatusPill(r.status)}</div>
      </div>`).join('');
    $$('#dash-requests-list .list-row').forEach(el=> el.onclick = ()=>{ const req=DB.requests.find(x=>x.code===el.dataset.req); if(req) openRequestDetail(req); });
  }

  function renderDashDonors(){
    const eligible = DB.donors.filter(isEligible).slice().sort((a,b)=> new Date(b.lastDonation)-new Date(a.lastDonation));
    $('#dash-donor-sub').textContent = `${eligible.length} dari ${DB.donors.length} pendonor`;
    const top = eligible.slice(0,4);
    if(!top.length){ $('#dash-donors-list').innerHTML = `<div class="empty-state" style="padding:28px 10px"><div class="empty-icon">${ICO.people}</div><div class="empty-title" style="font-size:14px">Belum ada pendonor siap</div><div class="empty-msg">Pendonor akan muncul setelah masa tunggu 60 hari.</div></div>`; return; }
    $('#dash-donors-list').innerHTML = top.map(d=>`
      <div class="list-row" data-donor="${esc(d.id)}">
        ${avatar(d.name)}
        <div class="lr-body"><div class="lr-title">${esc(d.name)}</div><div class="lr-sub">${esc(d.bloodType)} &bull; ${esc(d.city)} &bull; ${d.totalDonations}x donor</div></div>
        <div class="lr-right">${pillStatus('Siap','green',{dot:false})}</div>
      </div>`).join('');
    $$('#dash-donors-list .list-row').forEach(el=> el.onclick = ()=>{ const d=DB.donors.find(x=>x.id===el.dataset.donor); if(d) openDonorDetail(d); });
  }

  function renderDashInfo(){
    $('#dash-info-list').innerHTML = DB.infos.map((info, idx)=>`
      <div class="info-row" data-info-idx="${idx}">
        <div class="lr-icon" style="background:var(--blue-soft);color:var(--blue)">${ICO.campaign}</div>
        <div class="lr-body" style="min-width:0"><div class="lr-title" style="display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">${esc(info.title)}</div><div class="lr-sub">${esc(info.tag)} &bull; ${esc(formatDate(info.date))}</div></div>
        <svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M9 6l6 6-6 6"/></svg>
      </div>`).join('');
    $$('#dash-info-list .info-row').forEach(el=> el.onclick = ()=>{ const info=DB.infos[Number(el.dataset.infoIdx)]; if(info) showInfoModal(info); });
  }
  // ---------- Hero ----------
  function getHeroSlides(){
    const critical = DB.stock.find(s=>stockStatus(s)==='Kritis') || DB.stock.slice().sort((a,b)=>stockTotal(a)-stockTotal(b))[0];
    const pendingCito = citoActive().length;
    const ready = eligibleDonorsCount();
    return [
      {tag:'Stok Menipis', icon:ICO.warn, cta:'Lihat Stok', ctaColor:'var(--primary)',
        title: critical ? `Stok darah ${critical.bloodType} perlu perhatian segera` : 'Pantau stok darah secara real-time',
        desc: critical ? `Tersisa ${stockTotal(critical)} kantong untuk golongan ${critical.bloodType}. Koordinasikan donor atau permintaan antar unit agar layanan tetap aman.` : 'Pantau ketersediaan kantong darah per golongan dan komponen secara real-time.',
        bg:'linear-gradient(135deg, #5E0710 0%, #A90F1B 50%, #D93844 100%)',
        decorA:{w:260,h:260,top:-80,right:280}, decorB:{w:300,h:300,bottom:-120,right:-60},
        artIcon:ICO.drop, glassA:{label:'Stok tersedia', value: critical?`${stockTotal(critical)} kantong`:`${totalBags()} kantong`}, glassB:{label:'Status', value: critical?stockStatus(critical):'Aman'},
        onClick: ()=> go('stock', {stockQuery: critical?critical.bloodType:''})},
      {tag:'Layanan 24 Jam', icon:ICO.bolt, cta:'Buat Permintaan', ctaColor:'#A34100',
        title:'Permintaan darah cito, satu langkah dari ruang perawatan',
        desc: pendingCito>0 ? `${pendingCito} permintaan cito sedang aktif. Ajukan atau tindak lanjuti permintaan agar kebutuhan ruang perawatan segera terpenuhi.` : 'Ajukan dan pantau permintaan darah cito langsung dari sistem, cepat dan terdokumentasi.',
        bg:'linear-gradient(135deg, #7A2E00 0%, #C05600 50%, #F08A24 100%)',
        decorA:{w:240,h:240,top:-70,right:260}, decorB:{w:260,h:260,bottom:-100,right:-40},
        artIcon:ICO.bolt, glassA:{label:'Permintaan aktif', value:`${activeRequests().length} permintaan`}, glassB:{label:'Cito aktif', value:`${pendingCito} permintaan`},
        onClick: ()=> openCreateRequestModal()},
      {tag:'Bank Darah RSUD', icon:ICO.heart, cta:'Lihat Pendonor', ctaColor:'#175A40',
        title:'Setetes darah Anda, harapan bagi sesama',
        desc: ready>0 ? `${ready} pendonor siap donor saat ini. Ajak masyarakat sekitar untuk donor rutin dan bantu jaga ketersediaan darah.` : 'Mari bergabung menjadi pendonor sukarela dan bantu jaga ketersediaan darah di RSUD Polewali Mandar.',
        bg:'linear-gradient(135deg, #0E4D3A 0%, #1A7A5A 50%, #44B78E 100%)',
        decorA:{w:260,h:260,top:-90,right:260}, decorB:{w:280,h:280,bottom:-110,right:-50},
        artIcon:ICO.heart, glassA:{label:'Pendonor siap', value:`${ready} orang`}, glassB:{label:'Total pendonor', value:`${DB.donors.length} orang`},
        onClick: ()=> go('donors')},
    ];
  }
  function renderHero(){
    const slides = getHeroSlides(); state._heroSlides = slides; if(state.heroIndex >= slides.length) state.heroIndex = 0;
    $('#hero-slides').innerHTML = slides.map((s,i)=>`
      <div class="hero-slide ${i===state.heroIndex?'active':''}" style="background:${s.bg}">
        <span class="hero-decor" style="width:${s.decorA.w}px;height:${s.decorA.h}px;top:${s.decorA.top}px;right:${s.decorA.right}px"></span>
        <span class="hero-decor" style="width:${s.decorB.w}px;height:${s.decorB.h}px;bottom:${s.decorB.bottom}px;right:${s.decorB.right}px"></span>
        <div class="hero-watermark">${ICO.drop}</div>
        <div class="hero-slide-content">
          <div class="hero-copy">
            <span class="hero-tag">${s.icon}<span>${esc(s.tag)}</span></span>
            <h2 class="hero-title">${esc(s.title)}</h2>
            <p class="hero-desc">${esc(s.desc)}</p>
            <button class="hero-cta" data-hero-cta="${i}" style="color:${s.ctaColor}"><span>${esc(s.cta)}</span>${ICO.arrow}</button>
          </div>
          <div class="hero-art" aria-hidden="true">
            <div class="hero-circle-big">${s.artIcon}</div>
            <div class="hero-glass a">${ICO.blood}<div><span class="hero-glass-label">${esc(s.glassA.label)}</span><span class="hero-glass-value">${esc(s.glassA.value)}</span></div></div>
            <div class="hero-glass b">${ICO.check}<div><span class="hero-glass-label">${esc(s.glassB.label)}</span><span class="hero-glass-value">${esc(s.glassB.value)}</span></div></div>
          </div>
        </div>
      </div>`).join('');
    $('#hero-dots').innerHTML = slides.map((_,i)=>`<button class="hero-dot ${i===state.heroIndex?'active':''}" data-hero-dot="${i}" aria-label="Slide ${i+1}"></button>`).join('');
    $$('#hero-slides [data-hero-cta]').forEach(btn=> btn.onclick = (e)=>{ e.stopPropagation(); slides[Number(btn.dataset.heroCta)].onClick(); });
    $$('#hero-dots [data-hero-dot]').forEach(btn=> btn.onclick = ()=>{ setHeroIndex(Number(btn.dataset.heroDot)); restartHeroAuto(); });
  }
  function setHeroIndex(i){ const slides=state._heroSlides||getHeroSlides(); state.heroIndex=((i%slides.length)+slides.length)%slides.length; $$('#hero-slides .hero-slide').forEach((el,idx)=>el.classList.toggle('active',idx===state.heroIndex)); $$('#hero-dots .hero-dot').forEach((el,idx)=>el.classList.toggle('active',idx===state.heroIndex)); }
  function nextHero(){ setHeroIndex(state.heroIndex+1); }
  function prevHero(){ setHeroIndex(state.heroIndex-1); }
  function startHeroAuto(){ stopHeroAuto(); state.heroTimer=setInterval(()=>{ nextHero(); }, 5000); }
  function stopHeroAuto(){ if(state.heroTimer){ clearInterval(state.heroTimer); state.heroTimer=null; } }
  function restartHeroAuto(){ startHeroAuto(); }
  // ---------- Stock ----------
  function syncStockPills(){
    $$('#stock-pills .pill').forEach(b=>{
      const f=b.dataset.filter;
      const active = (state.stockStatus==='all' && f==='all') || (state.stockStatus==='Aman'&&f==='aman') || (state.stockStatus==='Menipis'&&f==='menipis') || (state.stockStatus==='Kritis'&&f==='kritis');
      b.classList.toggle('active', active);
    });
  }
  function renderStock(){
    const q=($('#stock-search').value||'').trim().toLowerCase(); state.stockQuery=$('#stock-search').value||''; $('#stock-search-clear').style.display=state.stockQuery?'flex':'none';
    $('#stock-summary').innerHTML = [
      {label:'Total kantong', value:formatNumber(totalBags()), icon:ICO.blood, color:'var(--primary)', bg:'var(--primary-soft)'},
      {label:'Golongan aman', value:`${safeTypes()}`, icon:ICO.check, color:'var(--green)', bg:'var(--green-soft)'},
      {label:'Golongan menipis', value:`${lowTypes()}`, icon:ICO.warn, color:'var(--amber)', bg:'var(--amber-soft)'},
      {label:'Golongan kritis', value:`${criticalTypes()}`, icon:ICO.warn, color:'var(--red)', bg:'var(--red-soft)'},
    ].map(s=>`<div class="mini-card"><div class="mini-icon" style="background:${s.bg};color:${s.color}">${s.icon}</div><div style="min-width:0"><div class="mini-label">${esc(s.label)}</div><div class="mini-value">${esc(s.value)}</div></div></div>`).join('');
    const all=DB.stock;
    $('#stock-count-all').textContent=all.length; $('#stock-count-aman').textContent=all.filter(s=>stockStatus(s)==='Aman').length; $('#stock-count-menipis').textContent=all.filter(s=>stockStatus(s)==='Menipis').length; $('#stock-count-kritis').textContent=all.filter(s=>stockStatus(s)==='Kritis').length;
    const filtered = all.filter(s=>{ const st=stockStatus(s); if(state.stockStatus!=='all' && st!==state.stockStatus) return false; if(!q) return true; return `${s.bloodType} ${st} prc wb tc ffp golongan darah stok`.toLowerCase().includes(q); });
    const tbody=$('#stock-tbody');
    if(!filtered.length){ tbody.innerHTML=''; $('#stock-empty').style.display='flex'; }
    else { $('#stock-empty').style.display='none'; tbody.innerHTML = filtered.map(s=>{ const total=stockTotal(s); const st=stockStatus(s); return `<tr>
      <td><div class="cell-person"><div class="blood-type-mark">${ICO.drop}</div><div><div class="blood-type-name">${esc(s.bloodType)}</div><div class="td-muted">Golongan darah</div></div></div></td>
      <td class="ar">${s.prc}</td><td class="ar">${s.wb}</td><td class="ar">${s.tc}</td><td class="ar">${s.ffp}</td><td class="ar td-bold">${total}</td>
      <td>${stockPill(st)}</td><td class="ar"><button class="row-btn" data-stock-edit="${esc(s.bloodType)}">Perbarui</button></td></tr>`; }).join('');
      $$('#stock-tbody [data-stock-edit]').forEach(btn=> btn.onclick = ()=> openStockUpdateModal(btn.dataset.stockEdit)); }
  }

  function openStockUpdateModal(presetType){
    let bloodType = presetType || (DB.stock[0] && DB.stock[0].bloodType) || 'A+';
    let component = 'PRC'; let mode='add'; let amount='';
    const render = ()=>{
      const available = availableBags(bloodType, component);
      openModal({ title:'Perbarui Stok Darah', subtitle:'Pilih golongan, komponen, lalu jumlah kantong yang ditambah atau dikurangi.',
        body:`<div class="form-modal">
          <div class="form-row-2"><div class="field"><label class="label">Golongan darah</label><div class="select-wrap"><select id="m-stock-type" class="input select">${BLOOD_TYPES.map(t=>`<option value="${t}" ${t===bloodType?'selected':''}>${t}</option>`).join('')}</select></div></div>
          <div class="field"><label class="label">Komponen</label><div class="select-wrap"><select id="m-stock-comp" class="input select">${COMPONENTS.map(c=>`<option value="${c}" ${c===component?'selected':''}>${c}</option>`).join('')}</select></div></div></div>
          <div class="field"><label class="label">Mode perubahan</label><div class="stock-mode-row">
            <button type="button" class="mode-btn ${mode==='add'?'active add':''}" id="m-stock-mode-add"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/></svg>Tambah stok</button>
            <button type="button" class="mode-btn ${mode==='sub'?'active sub':''}" id="m-stock-mode-sub"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M8 12h8"/></svg>Kurangi stok</button>
          </div></div>
          <div class="field"><label class="label">Jumlah kantong</label><input id="m-stock-amount" type="number" min="1" class="input" placeholder="Contoh: 5" value="${esc(amount)}"><div class="field-error" id="err-m-stock-amount"></div></div>
          <div class="avail-box ${available===0?'red':'blue'}">Tersedia saat ini: <b>${available} kantong</b> ${esc(component)} untuk golongan ${esc(bloodType)}.</div>
        </div>`,
        footer:`<button class="btn btn-outline" id="m-stock-cancel">Batal</button><button class="btn btn-primary" id="m-stock-save">Simpan Perubahan</button>` });
      $('#m-stock-type').onchange=e=>{ bloodType=e.target.value; render(); };
      $('#m-stock-comp').onchange=e=>{ component=e.target.value; render(); };
      $('#m-stock-mode-add').onclick=()=>{ mode='add'; render(); };
      $('#m-stock-mode-sub').onclick=()=>{ mode='sub'; render(); };
      $('#m-stock-amount').oninput=e=>{ amount=e.target.value; };
      $('#m-stock-cancel').onclick=closeModal;
      $('#m-stock-save').onclick=()=>{
        const raw=$('#m-stock-amount').value; const n=parseInt(raw,10); const err=$('#err-m-stock-amount');
        if(!raw||isNaN(n)||n<1){ err.textContent='Jumlah kantong minimal 1.'; return; }
        const avail=availableBags(bloodType,component); if(mode==='sub' && n>avail){ err.textContent=`Stok ${component} ${bloodType} hanya ${avail} kantong.`; return; }
        const item=findStock(bloodType); if(!item) return; const key=component.toLowerCase(); item[key]=Math.max(0,(+item[key]||0)+(mode==='add'?n:-n)); item.updatedAt=new Date().toISOString();
        saveData(); closeModal(); showToast(`Stok ${component} ${bloodType} berhasil diperbarui.`); refreshCurrent();
      };
      setTimeout(()=>{ const a=$('#m-stock-amount'); if(a) a.focus(); }, 50);
    };
    render();
  }
  // ---------- Donors ----------
  function renderDonors(){
    const q=($('#donor-search').value||'').trim().toLowerCase(); state.donorQuery=$('#donor-search').value||''; $('#donor-search-clear').style.display=state.donorQuery?'flex':'none';
    const eligible=DB.donors.filter(isEligible).length; const totalDonations=DB.donors.reduce((a,d)=>a+(+d.totalDonations||0),0);
    $('#donor-summary').innerHTML = [
      {label:'Total pendonor', value:formatNumber(DB.donors.length), icon:ICO.people, color:'var(--primary)', bg:'var(--primary-soft)'},
      {label:'Siap donor', value:formatNumber(eligible), icon:ICO.check, color:'var(--green)', bg:'var(--green-soft)'},
      {label:'Total donasi tercatat', value:formatNumber(totalDonations), icon:ICO.blood, color:'var(--blue)', bg:'var(--blue-soft)'},
    ].map(s=>`<div class="mini-card"><div class="mini-icon" style="background:${s.bg};color:${s.color}">${s.icon}</div><div style="min-width:0"><div class="mini-label">${esc(s.label)}</div><div class="mini-value">${esc(s.value)}</div></div></div>`).join('');
    $('#donor-count-all').textContent=DB.donors.length; $('#donor-count-eligible').textContent=eligible; $('#donor-count-not').textContent=DB.donors.length-eligible;
    const bloodFilter=$('#donor-blood-filter').value||'all'; state.donorBlood=bloodFilter;
    const filtered=DB.donors.filter(d=>{ const ok=isEligible(d); if(state.donorEligible==='eligible'&&!ok) return false; if(state.donorEligible==='not'&&ok) return false; if(bloodFilter!=='all'&&d.bloodType!==bloodFilter) return false; if(!q) return true; return `${d.name} ${d.nik} ${d.phone} ${d.city} ${d.bloodType} ${eligibilityLabel(d)} ${d.gender}`.toLowerCase().includes(q); });
    const tbody=$('#donor-tbody');
    if(!filtered.length){ tbody.innerHTML=''; $('#donor-empty').style.display='flex'; }
    else { $('#donor-empty').style.display='none'; tbody.innerHTML = filtered.map(d=>{ const ok=isEligible(d); return `<tr>
      <td><div class="cell-person">${avatar(d.name)}<div class="cell-stack" style="min-width:0"><span class="top">${esc(d.name)}</span><span class="sub">${esc(d.city)} &bull; ${esc(d.gender)}</span></div></div></td>
      <td><span class="blood-badge">${esc(d.bloodType)}</span></td>
      <td>${esc(d.phone)}</td>
      <td>${esc(formatDate(d.lastDonation))}</td>
      <td class="ar" style="font-weight:700;color:var(--ink)">${d.totalDonations}x</td>
      <td>${pillStatus(eligibilityLabel(d), ok?'green':'amber', {dot:false})}</td>
      <td class="ar"><button class="row-btn" data-donor-detail="${esc(d.id)}">Detail</button></td></tr>`; }).join('');
      $$('#donor-tbody [data-donor-detail]').forEach(btn=> btn.onclick = ()=>{ const d=DB.donors.find(x=>x.id===btn.dataset.donorDetail); if(d) openDonorDetail(d); }); }
  }

  function openDonorDetail(d){
    const ok=isEligible(d);
    openModal({ title:'Detail Pendonor', body:`
      <div class="profile-head"><div class="avatar" style="width:46px;height:46px;font-size:15px"><span>${esc(initialsOf(d.name))}</span></div><div><div class="profile-name" style="font-size:15px">${esc(d.name)}</div><div style="margin-top:4px">${pillStatus(eligibilityLabel(d), ok?'green':'amber',{dot:false})}</div></div></div>
      <div class="detail-divider"></div>
      <div class="detail-grid">
        <div class="detail-row"><span class="ico">${ICO.blood}</span><span class="k">Golongan</span><span class="v">${esc(d.bloodType)}</span></div>
        <div class="detail-row"><span class="ico">${ICO.phone}</span><span class="k">Nomor HP</span><span class="v">${esc(d.phone)}</span></div>
        <div class="detail-row"><span class="ico">${ICO.user}</span><span class="k">NIK</span><span class="v">${esc(d.nik)}</span></div>
        <div class="detail-row"><span class="ico">${ICO.pin}</span><span class="k">Domisili</span><span class="v">${esc(d.city)}</span></div>
        <div class="detail-row"><span class="ico">${ICO.cal}</span><span class="k">Donor terakhir</span><span class="v">${esc(formatDate(d.lastDonation))}</span></div>
        <div class="detail-row"><span class="ico">${ICO.check}</span><span class="k">Total donasi</span><span class="v">${d.totalDonations} kali</span></div>
      </div>
      <div class="detail-callout ${ok?'green':'amber'}">${ok?ICO.check:ICO.clock}<span>${ok?'Pendonor ini memenuhi masa tunggu 60 hari dan siap dihubungi untuk donor berikutnya.':'Pendonor ini belum melewati masa tunggu 60 hari sejak donor terakhir.'}</span></div>`,
      footer:`<button class="btn btn-outline" id="donor-detail-close">Tutup</button>` });
    $('#donor-detail-close').onclick=closeModal;
  }

  function openAddDonorModal(){
    let bloodType='A+'; let gender='Laki-laki';
    openModal({ title:'Tambah Pendonor', subtitle:'Isi data pendonor baru. Pendonor yang baru ditambahkan dianggap siap donor.', wide:true,
      body:`<div class="form-modal">
        <div class="form-row-2"><div class="field"><label class="label">Nama lengkap <span class="req">*</span></label><input id="m-donor-name" class="input" placeholder="Nama sesuai KTP"><div class="field-error" id="err-m-donor-name"></div></div>
        <div class="field"><label class="label">NIK <span class="req">*</span></label><input id="m-donor-nik" class="input" placeholder="16 digit NIK" maxlength="20"><div class="field-error" id="err-m-donor-nik"></div></div></div>
        <div class="form-row-2"><div class="field"><label class="label">Nomor HP <span class="req">*</span></label><input id="m-donor-phone" class="input" placeholder="08xx xxxx xxxx"><div class="field-error" id="err-m-donor-phone"></div></div>
        <div class="field"><label class="label">Domisili / Kota <span class="req">*</span></label><input id="m-donor-city" class="input" placeholder="Contoh: Polewali"><div class="field-error" id="err-m-donor-city"></div></div></div>
        <div class="form-row-2"><div class="field"><label class="label">Golongan darah</label><div class="select-wrap"><select id="m-donor-blood" class="input select">${BLOOD_TYPES.map(t=>`<option ${t===bloodType?'selected':''}>${t}</option>`).join('')}</select></div></div>
        <div class="field"><label class="label">Jenis kelamin</label><div class="select-wrap"><select id="m-donor-gender" class="input select"><option ${gender==='Laki-laki'?'selected':''}>Laki-laki</option><option ${gender==='Perempuan'?'selected':''}>Perempuan</option></select></div></div></div>
      </div>`,
      footer:`<button class="btn btn-outline" id="m-donor-cancel">Batal</button><button class="btn btn-primary" id="m-donor-save">Simpan Pendonor</button>` });
    $('#m-donor-cancel').onclick=closeModal;
    $('#m-donor-save').onclick=()=>{
      const name=$('#m-donor-name').value.trim(); const nikRaw=$('#m-donor-nik').value.trim(); const phone=$('#m-donor-phone').value.trim(); const city=$('#m-donor-city').value.trim();
      bloodType=$('#m-donor-blood').value; gender=$('#m-donor-gender').value; let ok=true; const setErr=(id,msg)=>{ const el=$(id); el.textContent=msg||''; if(msg) ok=false; };
      setErr('#err-m-donor-name', name?'':'Nama lengkap wajib diisi.');
      const digits=nikRaw.replace(/\D/g,''); setErr('#err-m-donor-nik', (digits.length>=8 && digits.length<=20)? '' : 'NIK minimal 8 digit angka.');
      setErr('#err-m-donor-phone', phone ? (/^[0-9+\-\s]{9,18}$/.test(phone)?'':'Nomor HP tidak valid (9-18 digit).') : 'Nomor HP wajib diisi.');
      setErr('#err-m-donor-city', city?'':'Domisili wajib diisi.'); if(!ok) return;
      let max=0; DB.donors.forEach(x=>{ const n=parseInt(String(x.id).replace(/\D/g,''),10); if(!isNaN(n)&&n>max) max=n; });
      const id='D-'+String(max+1).padStart(3,'0'); const maskedNik=`7602 **** ${digits.slice(-4).padStart(4,'0')}`;
      DB.donors.unshift({id,name,nik:maskedNik,bloodType,phone,city,gender,lastDonation:new Date().toISOString().slice(0,10),totalDonations:1});
      saveData(); closeModal(); showToast('Pendonor baru berhasil ditambahkan.'); refreshCurrent();
    };
  }
  // ---------- Requests ----------
  function renderRequests(){
    const q=($('#request-search').value||'').trim().toLowerCase(); state.reqQuery=$('#request-search').value||''; $('#request-search-clear').style.display=state.reqQuery?'flex':'none';
    const total=DB.requests.length; const pending=DB.requests.filter(r=>r.status==='Menunggu').length; const process=DB.requests.filter(r=>r.status==='Diproses').length; const done=DB.requests.filter(r=>r.status==='Terpenuhi').length;
    $('#request-summary').innerHTML = [
      {label:'Total permintaan', value:formatNumber(total), icon:ICO.doc, color:'var(--primary)', bg:'var(--primary-soft)'},
      {label:'Menunggu', value:formatNumber(pending), icon:ICO.clock, color:'var(--amber)', bg:'var(--amber-soft)'},
      {label:'Diproses', value:formatNumber(process), icon:ICO.bolt, color:'var(--blue)', bg:'var(--blue-soft)'},
      {label:'Terpenuhi', value:formatNumber(done), icon:ICO.check, color:'var(--green)', bg:'var(--green-soft)'},
    ].map(s=>`<div class="mini-card"><div class="mini-icon" style="background:${s.bg};color:${s.color}">${s.icon}</div><div style="min-width:0"><div class="mini-label">${esc(s.label)}</div><div class="mini-value">${esc(s.value)}</div></div></div>`).join('');
    $('#req-count-all').textContent=total; $('#req-count-menunggu').textContent=pending; $('#req-count-diproses').textContent=process; $('#req-count-terpenuhi').textContent=done; $('#req-count-ditolak').textContent=DB.requests.filter(r=>r.status==='Ditolak').length;
    const filtered = DB.requests.filter(r=>{ if(state.reqStatus!=='all' && r.status!==state.reqStatus) return false; if(!q) return true; return `${r.code} ${r.patient} ${r.room} ${r.bloodType} ${r.component} ${r.status} ${r.priority}`.toLowerCase().includes(q); }).sort((a,b)=> new Date(b.createdAt)-new Date(a.createdAt));
    const tbody=$('#request-tbody');
    if(!filtered.length){ tbody.innerHTML=''; $('#request-empty').style.display='flex'; }
    else { $('#request-empty').style.display='none'; tbody.innerHTML = filtered.map(r=>{
        const active=(r.status==='Menunggu'||r.status==='Diproses');
        const actions = active ? `
          <div class="action-menu-wrap">
            <button class="kebab" data-req-menu="${esc(r.code)}" aria-label="Aksi"><svg viewBox="0 0 24 24" fill="currentColor"><circle cx="5" cy="12" r="1.8"/><circle cx="12" cy="12" r="1.8"/><circle cx="19" cy="12" r="1.8"/></svg></button>
            <div class="action-menu" id="req-menu-${esc(r.code)}">
              <button data-req-action="detail" data-code="${esc(r.code)}">${ICO.search.replace('stroke-width="1.8"','stroke-width="1.8"')}<span>Detail</span></button>
              ${r.status==='Menunggu' ? `<button data-req-action="process" data-code="${esc(r.code)}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83"/></svg><span>Proses</span></button>` : ''}
              <button data-req-action="fulfill" data-code="${esc(r.code)}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20 6L9 17l-5-5"/></svg><span>Tandai Terpenuhi</span></button>
              <button data-req-action="reject" data-code="${esc(r.code)}" class="danger"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/></svg><span>Tolak</span></button>
            </div>
          </div>` : `<button class="row-btn" data-req-action="detail" data-code="${esc(r.code)}">Detail</button>`;
        return `<tr>
          <td><div class="cell-stack"><span class="top">${esc(r.code)}</span><span class="sub">${esc(r.patient)}</span></div></td>
          <td>${esc(r.room)}</td>
          <td><span class="blood-badge">${esc(r.bloodType)}</span></td>
          <td style="font-size:12.5px;color:var(--muted)">${esc(r.component)}</td>
          <td>${priorityPill(r.priority)}</td>
          <td style="font-size:12.5px;color:var(--muted)">${esc(timeAgo(r.createdAt))}</td>
          <td>${requestStatusPill(r.status)}</td>
          <td class="ar"><div class="table-actions">${actions}</div></td>
        </tr>`; }).join('');
      bindRequestActions(); }
  }

  function bindRequestActions(){
    $$('#request-tbody [data-req-menu]').forEach(btn=>{
      btn.onclick = (e)=>{ e.stopPropagation(); const code=btn.dataset.reqMenu; const menu=document.getElementById('req-menu-'+code); const wasOpen=menu && menu.classList.contains('open'); $$('.action-menu').forEach(m=>m.classList.remove('open')); if(menu && !wasOpen) menu.classList.add('open'); };
    });
    $$('#request-tbody [data-req-action]').forEach(btn=>{
      btn.onclick = (e)=>{ e.stopPropagation(); $$('.action-menu').forEach(m=>m.classList.remove('open')); const code=btn.dataset.code; const action=btn.dataset.reqAction; const req=DB.requests.find(r=>r.code===code); if(!req) return;
        if(action==='detail') openRequestDetail(req);
        else if(action==='process'){ req.status='Diproses'; saveData(); showToast(`${req.code} diproses.`); refreshCurrent(); }
        else if(action==='fulfill') fulfillRequest(req);
        else if(action==='reject') rejectRequest(req);
      };
    });
  }

  function openRequestDetail(r){
    const isFinal = !(r.status==='Menunggu'||r.status==='Diproses');
    openModal({ title:'Detail Permintaan', subtitle:r.code, body:`
      <div class="detail-grid">
        <div class="detail-row"><span class="ico">${ICO.doc}</span><span class="k">Pasien</span><span class="v">${esc(r.patient)}</span></div>
        <div class="detail-row"><span class="ico">${ICO.building}</span><span class="k">Ruang</span><span class="v">${esc(r.room)}</span></div>
        <div class="detail-row"><span class="ico">${ICO.blood}</span><span class="k">Darah</span><span class="v">${esc(r.bloodType)} &bull; ${esc(r.component)} &bull; ${r.bags} kantong</span></div>
        <div class="detail-row"><span class="ico">${ICO.bolt}</span><span class="k">Prioritas</span><span class="v" id="detail-priority-slot"></span></div>
        <div class="detail-row"><span class="ico">${ICO.clock}</span><span class="k">Diajukan</span><span class="v">${esc(formatDateTime(r.createdAt))} (${esc(timeAgo(r.createdAt))})</span></div>
        <div class="detail-row"><span class="ico">${ICO.check}</span><span class="k">Status</span><span class="v" id="detail-status-slot"></span></div>
      </div>
      ${r.note ? `<div class="detail-divider"></div><div class="detail-note-label">Catatan</div><div class="detail-note">${esc(r.note)}</div>` : ''}
      ${r.status==='Terpenuhi' ? `<div class="detail-callout green">${ICO.check}<span>Permintaan ini telah terpenuhi dan stok terkait telah diperbarui.</span></div>` : ''}
      ${r.status==='Ditolak' ? `<div class="detail-callout red"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" style="width:16px;height:16px;flex:none"><circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/></svg><span>Permintaan ini ditolak. Stok tidak dikurangi.</span></div>` : ''}
      ${r.status==='Menunggu' ? `<div class="detail-callout amber">${ICO.clock}<span>Permintaan menunggu diproses oleh petugas Bank Darah.</span></div>` : ''}
      ${r.status==='Diproses' ? `<div class="detail-callout blue">${ICO.bolt}<span>Permintaan sedang disiapkan. Pastikan kantong darah dikonfirmasi saat diserahkan.</span></div>` : ''}
      `,
      footer: isFinal ? `<button class="btn btn-outline" id="req-detail-close">Tutup</button>` :
        `<button class="btn btn-outline" id="req-detail-close">Tutup</button>
         ${r.status==='Menunggu' ? `<button class="btn btn-outline" id="req-detail-process">Proses</button>`:''}
         <button class="btn btn-primary" id="req-detail-fulfill">Tandai Terpenuhi</button>` });
    $('#detail-priority-slot').innerHTML = priorityPill(r.priority);
    $('#detail-status-slot').innerHTML = requestStatusPill(r.status);
    $('#req-detail-close').onclick = closeModal;
    const proc=$('#req-detail-process'); if(proc) proc.onclick = ()=>{ r.status='Diproses'; saveData(); closeModal(); showToast(`${r.code} diproses.`); refreshCurrent(); };
    const ful=$('#req-detail-fulfill'); if(ful) ful.onclick = ()=>{ closeModal(); fulfillRequest(r); };
  }

  async function fulfillRequest(r){
    const available = availableBags(r.bloodType, r.component);
    if(available < r.bags){
      openModal({ title:'Stok tidak mencukupi', icon:`<div style="width:40px;height:40px;border-radius:12px;background:var(--red-soft);color:var(--red);display:flex;align-items:center;justify-content:center">${ICO.warn}</div>`,
        body:`<p style="font-size:13.5px;line-height:1.7;color:var(--ink-soft)">Permintaan <b>${esc(r.code)}</b> membutuhkan <b>${r.bags} kantong ${esc(r.component)} ${esc(r.bloodType)}</b>, tetapi stok tersedia hanya <b>${available} kantong</b>. Perbarui stok terlebih dahulu atau sesuaikan permintaan.</p>`,
        footer:`<button class="btn btn-outline" id="fulfill-no-stock-close">Tutup</button><button class="btn btn-primary" id="fulfill-no-stock-gostock">Buka Stok</button>` });
      $('#fulfill-no-stock-close').onclick = closeModal;
      $('#fulfill-no-stock-gostock').onclick = ()=>{ closeModal(); go('stock',{stockQuery:r.bloodType}); };
      return;
    }
    const ok = await confirmDialog({ title:'Tandai permintaan terpenuhi?', message:`${r.code} (${r.bloodType} ${r.component}, ${r.bags} kantong) akan ditandai terpenuhi dan stok akan dikurangi otomatis.`, confirmLabel:'Ya, penuhi' });
    if(!ok) return;
    const item=findStock(r.bloodType); if(item){ const key=r.component.toLowerCase(); item[key]=Math.max(0,(+item[key]||0)-r.bags); item.updatedAt=new Date().toISOString(); }
    r.status='Terpenuhi'; saveData(); showToast(`${r.code} terpenuhi. Stok ${r.component} ${r.bloodType} diperbarui.`); refreshCurrent();
  }

  async function rejectRequest(r){
    const ok = await confirmDialog({ title:'Tolak permintaan ini?', message:`${r.code} akan ditandai ditolak. Stok darah tidak akan dikurangi.`, confirmLabel:'Tolak Permintaan', danger:true });
    if(!ok) return;
    r.status='Ditolak'; saveData(); showToast(`${r.code} ditandai ditolak.`, {icon:'info'}); refreshCurrent();
  }

  function openCreateRequestModal(){
    const code = nextRequestCode();
    const rooms = ['IGD','ICU','NICU','Kamar Operasi','Rawat Inap Melati','Rawat Inap Anggrek','Rawat Inap Mawar','Rawat Jalan','Lainnya'];
    openModal({ title:'Buat Permintaan Darah', subtitle:`Kode permintaan: ${code}`, wide:true, body:`
      <div class="form-modal">
        <div class="form-row-2">
          <div class="field"><label class="label">Nama pasien <span class="req">*</span></label><input id="m-req-patient" class="input" placeholder="Contoh: Tn. Ahmad Yusuf"><div class="field-error" id="err-m-req-patient"></div></div>
          <div class="field"><label class="label">Ruang / unit <span class="req">*</span></label><div class="select-wrap"><select id="m-req-room" class="input select">${rooms.map(r=>`<option>${r}</option>`).join('')}</select></div></div>
        </div>
        <div class="form-row-2">
          <div class="field"><label class="label">Golongan darah</label><div class="select-wrap"><select id="m-req-blood" class="input select">${BLOOD_TYPES.map(t=>`<option ${t==='O+'?'selected':''}>${t}</option>`).join('')}</select></div></div>
          <div class="field"><label class="label">Komponen</label><div class="select-wrap"><select id="m-req-comp" class="input select">${COMPONENTS.map(c=>`<option value="${c}">${c} - ${COMPONENT_NAMES[c]}</option>`).join('')}</select></div></div>
        </div>
        <div class="form-row-2">
          <div class="field"><label class="label">Jumlah kantong <span class="req">*</span></label><input id="m-req-bags" type="number" min="1" class="input" placeholder="Contoh: 2" value="1"><div class="field-error" id="err-m-req-bags"></div></div>
          <div class="field"><label class="label">Prioritas</label><div class="select-wrap"><select id="m-req-priority" class="input select"><option>Normal</option><option>Urgent</option><option>Cito</option></select></div></div>
        </div>
        <div class="field"><label class="label">Catatan (opsional)</label><textarea id="m-req-note" class="input" rows="3" placeholder="Indikasi klinis / catatan tambahan"></textarea></div>
        <div class="avail-box blue" id="m-req-avail"></div>
      </div>`,
      footer:`<button class="btn btn-outline" id="m-req-cancel">Batal</button><button class="btn btn-primary" id="m-req-save">Simpan Permintaan</button>` });
    const updateAvail = ()=>{ const bt=$('#m-req-blood').value; const comp=$('#m-req-comp').value; const av=availableBags(bt,comp); const box=$('#m-req-avail'); box.className='avail-box '+(av===0?'red':'blue'); box.innerHTML=`Stok tersedia: <b>${av} kantong</b> ${esc(comp)} untuk golongan ${esc(bt)}.`; };
    $('#m-req-blood').onchange=updateAvail; $('#m-req-comp').onchange=updateAvail; updateAvail();
    $('#m-req-cancel').onclick=closeModal;
    $('#m-req-save').onclick=()=>{
      const patient=$('#m-req-patient').value.trim(); const room=$('#m-req-room').value; const bloodType=$('#m-req-blood').value; const component=$('#m-req-comp').value;
      const bagsRaw=$('#m-req-bags').value; const bags=parseInt(bagsRaw,10); const priority=$('#m-req-priority').value; const note=$('#m-req-note').value.trim();
      let ok=true; const setErr=(id,msg)=>{ const el=$(id); el.textContent=msg||''; if(msg) ok=false; };
      setErr('#err-m-req-patient', patient?'':'Nama pasien wajib diisi.'); setErr('#err-m-req-bags', (!bagsRaw||isNaN(bags)||bags<1)?'Jumlah kantong minimal 1.':''); if(!ok) return;
      DB.requests.unshift({code,patient,room,bloodType,component,bags,priority,status:'Menunggu',createdAt:new Date().toISOString(),note});
      saveData(); closeModal(); showToast(`Permintaan ${code} berhasil dibuat.`); refreshCurrent();
    };
  }
  // ---------- Search page ----------
  function renderSearchPage(){
    const q = ($('#page-search-input').value || state.searchQuery || '').trim();
    state.searchQuery = $('#page-search-input').value || '';
    $('#page-search-clear').style.display = q ? 'flex':'none';
    $$('.qq-chip').forEach(ch=> ch.classList.toggle('active', ch.dataset.q.toLowerCase() === q.toLowerCase() && q !== ''));

    const all = searchAll(q);
    const countBy = {stok:0, pendonor:0, permintaan:0, informasi:0}; all.forEach(r=>{ if(countBy[r.category]!==undefined) countBy[r.category]++; });
    $('#sc-all').textContent = q ? all.length : '';
    $('#sc-stok').textContent = q ? countBy.stok : '';
    $('#sc-pendonor').textContent = q ? countBy.pendonor : '';
    $('#sc-permintaan').textContent = q ? countBy.permintaan : '';
    $('#sc-informasi').textContent = q ? countBy.informasi : '';

    const area=$('#search-results'); const empty=$('#search-empty-state');
    if(!q){
      empty.style.display='block';
      empty.querySelector('.empty-icon').innerHTML = ICO.search;
      empty.querySelector('.empty-title').textContent = 'Mulai pencarian Anda';
      empty.querySelector('.empty-msg').textContent = 'Ketik kata kunci pada kolom di atas. Hasil dari kategori stok darah, pendonor, permintaan, dan informasi akan muncul secara langsung.';
      area.innerHTML=''; return;
    }
    const cat=state.searchCat; const filtered = cat==='all'?all:all.filter(r=>r.category===cat);
    if(!filtered.length){
      empty.style.display='block';
      empty.querySelector('.empty-icon').innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5M8 11h6"/></svg>';
      empty.querySelector('.empty-title').textContent = 'Hasil tidak ditemukan';
      empty.querySelector('.empty-msg').textContent = `Tidak ada data yang cocok dengan "${q}". Coba kata kunci lain atau pilih kategori berbeda.`;
      area.innerHTML=''; return;
    }
    empty.style.display='none';
    const groups=[{key:'stok',label:'Stok Darah'},{key:'pendonor',label:'Pendonor'},{key:'permintaan',label:'Permintaan'},{key:'informasi',label:'Informasi'}].filter(g=>cat==='all'||cat===g.key);
    let html = `<div class="search-result-meta">Menampilkan <strong>${filtered.length}</strong> hasil untuk "<strong>${esc(q)}</strong>"</div>`;
    for(const g of groups){
      const items = filtered.filter(r=>r.category===g.key); if(!items.length) continue; const meta=catMeta(g.key);
      html += `<div class="result-group"><div class="result-group-head"><div class="rg-icon" style="background:${meta.bg};color:${meta.color}">${meta.icon}</div><div class="rg-title">${esc(g.label)}</div><span class="rg-count" style="background:${meta.bg};color:${meta.color}">${items.length}</span></div>
        <div class="result-card">${items.map(r=>`<div class="result-item" data-sr-cat="${esc(r.category)}" data-sr-title="${esc(r.title)}" data-sr-payload='${esc(JSON.stringify(r.payload))}'>
          <div class="result-icon" style="background:${meta.bg};color:${meta.color}">${meta.icon}</div>
          <div class="result-body"><div class="result-title">${highlight(r.title,q)}</div><div class="result-sub">${highlight(r.subtitle,q)}</div></div>
          <span class="result-badge" style="background:${badgeBg(r.badgeKind)};color:${badgeFg(r.badgeKind)}">${esc(r.badge)}</span>
          <svg class="result-chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M9 6l6 6-6 6"/></svg>
        </div>`).join('')}</div></div>`;
    }
    area.innerHTML = html;
    $$('#search-results .result-item').forEach(el=> el.onclick = ()=> openSearchHit({category:el.dataset.srCat, payload:JSON.parse(el.dataset.srPayload), title:el.dataset.srTitle}));
  }
  function badgeBg(kind){ return {green:'var(--green-soft)',amber:'var(--amber-soft)',blue:'var(--blue-soft)',red:'var(--red-soft)',redsoft:'var(--primary-soft)'}[kind] || 'var(--field)'; }
  function badgeFg(kind){ return {green:'var(--green)',amber:'var(--amber)',blue:'var(--blue)',red:'var(--red)',redsoft:'var(--primary)'}[kind] || 'var(--muted)'; }

  function showInfoModal(info){
    openModal({ eyebrow: info.tag, title: info.title, icon:`<div style="width:40px;height:40px;border-radius:12px;background:var(--blue-soft);color:var(--blue);display:flex;align-items:center;justify-content:center">${ICO.campaign}</div>`,
      body:`<div style="font-size:12px;color:var(--muted);margin-bottom:10px">${esc(formatDate(info.date))}</div><div style="font-size:13.5px;line-height:1.75;color:var(--ink-soft);white-space:pre-wrap">${esc(info.body)}</div>`,
      footer:`<button class="btn btn-primary" id="info-close-btn">Tutup</button>` });
    $('#info-close-btn').onclick = closeModal;
  }
  // ---------- Forms / events ----------
  function setFieldError(id,msg){ const el=$(id); if(el) el.textContent=msg||''; }
  function clearLoginErrors(){ setFieldError('#err-login-email',''); setFieldError('#err-login-password',''); hideBanner('#login-error'); }
  function clearRegisterErrors(){ ['#err-reg-name','#err-reg-email','#err-reg-phone','#err-reg-password','#err-reg-confirm','#err-reg-terms'].forEach(id=>setFieldError(id,'')); hideBanner('#reg-error'); }
  function showBanner(id,msg){ const b=$(id); if(!b) return; b.style.display='flex'; const t=b.querySelector('.eb-text'); if(t) t.textContent=msg; }
  function hideBanner(id){ const b=$(id); if(b) b.style.display='none'; }
  function showLoginError(msg){ const b=$('#login-error'); b.style.display='flex'; $('#login-error-text').textContent=msg; }
  function showRegError(msg){ const b=$('#reg-error'); b.style.display='flex'; $('#reg-error-text').textContent=msg; }
  function isValidEmail(v){ return /^[\w.+-]+@[\w-]+(\.[\w-]+)+$/.test(String(v||'').trim()); }
  function isValidPhone(v){ return /^[0-9+\-\s]{9,18}$/.test(String(v||'').trim()); }
  function clearRegisterForm(){ $('#reg-name').value=''; $('#reg-email').value=''; $('#reg-phone').value=''; $('#reg-role').value='Pasien'; $('#reg-unit').value='Instalasi Bank Darah'; $('#reg-password').value=''; $('#reg-confirm').value=''; $('#reg-terms').checked=false; clearRegisterErrors(); }

  function bindEvents(){
    // login
    $('#login-form').addEventListener('submit', async (e)=>{
      e.preventDefault(); clearLoginErrors();
      const email=$('#login-email').value.trim(); const password=$('#login-password').value; const remember=$('#login-remember').checked;
      let ok=true;
      if(!email){ setFieldError('#err-login-email','Email wajib diisi.'); ok=false; }
      else if(!isValidEmail(email)){ setFieldError('#err-login-email','Format email tidak valid, contoh: nama@rsudpolman.go.id'); ok=false; }
      if(!password){ setFieldError('#err-login-password','Kata sandi wajib diisi.'); ok=false; }
      else if(password.length < 6){ setFieldError('#err-login-password','Kata sandi minimal 6 karakter.'); ok=false; }
      if(!ok) return;
      const btn=$('#btn-login'); btn.disabled=true; btn.querySelector('.btn-label').style.display='none'; btn.querySelector('.btn-ico-r').style.display='none'; btn.querySelector('.btn-spinner').style.display='inline-block';
      try{ const res=await login(email,password,remember); if(!res.ok){ showLoginError(res.error); return; } enterApp(); }
      finally { btn.disabled=false; btn.querySelector('.btn-label').style.display=''; btn.querySelector('.btn-ico-r').style.display=''; btn.querySelector('.btn-spinner').style.display='none'; }
    });
    $('#toggle-login-pass').onclick = ()=>{ const inp=$('#login-password'); const show=inp.type==='password'; inp.type=show?'text':'password'; $('#toggle-login-pass .eye-show').style.display=show?'none':'block'; $('#toggle-login-pass .eye-hide').style.display=show?'block':'none'; };
    $('#login-error-close').onclick = ()=> hideBanner('#login-error');
    $('#btn-fill-demo').onclick = ()=>{ $('#login-email').value='petugas@rsudpolman.go.id'; $('#login-password').value='petugas123'; clearLoginErrors(); };
    $('#btn-forgot').onclick = ()=>{ showLoginError('Fitur lupa kata sandi belum tersedia pada versi demo. Hubungi administrator.'); };
    $('#btn-to-register').onclick = ()=> showRegister();
    $('#btn-to-login').onclick = ()=>{ clearLoginErrors(); showLogin(); };
    $('#btn-reg-back').onclick = ()=>{ clearLoginErrors(); showLogin(); };

    // register
    $('#register-form').addEventListener('submit', async (e)=>{
      e.preventDefault(); clearRegisterErrors();
      const name=$('#reg-name').value.trim(); const email=$('#reg-email').value.trim(); const phone=$('#reg-phone').value.trim();
      const role=$('#reg-role').value; const unit=$('#reg-unit').value; const password=$('#reg-password').value; const confirm=$('#reg-confirm').value; const terms=$('#reg-terms').checked;
      let ok=true;
      if(!name){ setFieldError('#err-reg-name','Nama lengkap wajib diisi.'); ok=false; }
      if(!email){ setFieldError('#err-reg-email','Email wajib diisi.'); ok=false; } else if(!isValidEmail(email)){ setFieldError('#err-reg-email','Format email tidak valid, contoh: nama@rsudpolman.go.id'); ok=false; }
      if(!phone){ setFieldError('#err-reg-phone','Nomor HP wajib diisi.'); ok=false; } else if(!isValidPhone(phone)){ setFieldError('#err-reg-phone','Nomor HP tidak valid (9-18 digit).'); ok=false; }
      if(!password){ setFieldError('#err-reg-password','Kata sandi wajib diisi.'); ok=false; } else if(password.length < 6){ setFieldError('#err-reg-password','Kata sandi minimal 6 karakter.'); ok=false; }
      if(!confirm){ setFieldError('#err-reg-confirm','Konfirmasi kata sandi wajib diisi.'); ok=false; } else if(confirm !== password){ setFieldError('#err-reg-confirm','Konfirmasi kata sandi tidak sama.'); ok=false; }
      if(!terms){ setFieldError('#err-reg-terms','Anda perlu menyetujui ketentuan penggunaan.'); ok=false; }
      if(!ok) return;
      const btn=$('#btn-register'); btn.disabled=true; btn.querySelector('.btn-label').style.display='none'; btn.querySelector('.btn-ico-r').style.display='none'; btn.querySelector('.btn-spinner').style.display='inline-block';
      try{ const res=await register({name,email,phone,unit,password,role}); if(!res.ok){ showRegError(res.error); return; } enterApp(); showToast('Akun berhasil dibuat. Selamat datang di SIBD.'); }
      finally { btn.disabled=false; btn.querySelector('.btn-label').style.display=''; btn.querySelector('.btn-ico-r').style.display=''; btn.querySelector('.btn-spinner').style.display='none'; }
    });
    $('#toggle-reg-pass').onclick = ()=>{ const inp=$('#reg-password'); const show=inp.type==='password'; inp.type=show?'text':'password'; $('#toggle-reg-pass .eye-show').style.display=show?'none':'block'; $('#toggle-reg-pass .eye-hide').style.display=show?'block':'none'; };
    $('#toggle-reg-confirm').onclick = ()=>{ const inp=$('#reg-confirm'); const show=inp.type==='password'; inp.type=show?'text':'password'; $('#toggle-reg-confirm .eye-show').style.display=show?'none':'block'; $('#toggle-reg-confirm .eye-hide').style.display=show?'block':'none'; };
    $('#reg-error-close').onclick = ()=> hideBanner('#reg-error');

    // nav
    $$('#main-nav .nav-link').forEach(btn=> btn.onclick = ()=> go(btn.dataset.page));
    $$('#bottom-nav .bn-item').forEach(btn=> btn.onclick = ()=> go(btn.dataset.page));
    $('#brand-home').onclick = ()=> go('dashboard');

    // global search
    $('#global-search-input').addEventListener('input', handleGlobalSearchInput);
    $('#global-search-input').addEventListener('focus', handleGlobalSearchInput);
    $('#global-search-input').addEventListener('keydown', (e)=>{ if(e.key==='Escape'){ clearGlobalSearch(); $('#global-search-input').blur(); } if(e.key==='Enter'){ e.preventDefault(); submitGlobalSearch(); } });
    $('#global-search-clear').onclick = ()=>{ clearGlobalSearch(); $('#global-search-input').focus(); };
    $('#sp-see-all').onclick = submitGlobalSearch;
    $('#btn-mobile-search').onclick = ()=>{ go('search'); setTimeout(()=>$('#page-search-input').focus(), 100); };

    // profile / notif
    $('#profile-trigger').onclick = (e)=>{ e.stopPropagation(); toggleProfileMenu(); };
    $('#dd-profile').onclick = openProfileModal;
    $('#dd-logout').onclick = ()=>{ closeProfileMenu(); logout(); showLogin(); showToast('Anda telah keluar.', {icon:'info'}); };
    $('#btn-notif').onclick = (e)=>{ e.stopPropagation(); openNotifModal(); };

    // dashboard
    $('#dash-go-stock').onclick = ()=> go('stock');
    $('#dash-go-request').onclick = ()=> openCreateRequestModal();
    $('#dash-stock-link').onclick = ()=> go('stock');
    $('#dash-req-link').onclick = ()=> go('requests');
    $('#dash-donor-link').onclick = ()=> go('donors');
    $('#hero-prev').onclick = ()=>{ prevHero(); restartHeroAuto(); };
    $('#hero-next').onclick = ()=>{ nextHero(); restartHeroAuto(); };

    // stock
    $('#btn-open-stock-update').onclick = ()=> openStockUpdateModal();
    $('#stock-search').addEventListener('input', ()=> renderStock());
    $('#stock-search-clear').onclick = ()=>{ $('#stock-search').value=''; renderStock(); };
    $$('#stock-pills .pill').forEach(btn=> btn.onclick = ()=>{ $$('#stock-pills .pill').forEach(b=>b.classList.remove('active')); btn.classList.add('active'); const f=btn.dataset.filter; state.stockStatus = f==='all'?'all':(f==='aman'?'Aman':f==='menipis'?'Menipis':'Kritis'); renderStock(); });

    // donors
    $('#btn-open-add-donor').onclick = openAddDonorModal;
    $('#donor-search').addEventListener('input', ()=> renderDonors());
    $('#donor-search-clear').onclick = ()=>{ $('#donor-search').value=''; renderDonors(); };
    $$('#donor-pills .pill').forEach(btn=> btn.onclick = ()=>{ $$('#donor-pills .pill').forEach(b=>b.classList.remove('active')); btn.classList.add('active'); state.donorEligible = btn.dataset.filter; renderDonors(); });
    $('#donor-blood-filter').onchange = ()=> renderDonors();

    // requests
    $('#btn-open-create-request').onclick = openCreateRequestModal;
    $('#btn-empty-create-request').onclick = openCreateRequestModal;
    $('#request-search').addEventListener('input', ()=> renderRequests());
    $('#request-search-clear').onclick = ()=>{ $('#request-search').value=''; renderRequests(); };
    $$('#request-pills .pill').forEach(btn=> btn.onclick = ()=>{ $$('#request-pills .pill').forEach(b=>b.classList.remove('active')); btn.classList.add('active'); state.reqStatus = btn.dataset.filter; renderRequests(); });

    // search page
    $('#page-search-input').addEventListener('input', ()=>{ state.searchQuery=$('#page-search-input').value; renderSearchPage(); });
    $('#page-search-input').addEventListener('keydown', (e)=>{ if(e.key==='Escape'){ $('#page-search-input').value=''; state.searchQuery=''; renderSearchPage(); } });
    $('#page-search-clear').onclick = ()=>{ $('#page-search-input').value=''; state.searchQuery=''; renderSearchPage(); $('#page-search-input').focus(); };
    $$('.qq-chip').forEach(ch=> ch.onclick = ()=>{ $('#page-search-input').value=ch.dataset.q; state.searchQuery=ch.dataset.q; renderSearchPage(); });
    $$('#search-cat-pills .pill').forEach(btn=> btn.onclick = ()=>{ $$('#search-cat-pills .pill').forEach(b=>b.classList.remove('active')); btn.classList.add('active'); state.searchCat = btn.dataset.cat; renderSearchPage(); });

    // modal
    $('#modal-close').onclick = closeModal;
    $('#modal-backdrop').onclick = closeModal;
    document.addEventListener('keydown', (e)=>{ if(e.key==='Escape'){ if($('#modal-root').classList.contains('show')) closeModal(); else { closeProfileMenu(); hideSearchPopover(); $$('.action-menu').forEach(m=>m.classList.remove('open')); } } });
    document.addEventListener('click', (e)=>{
      const profileWrap=document.querySelector('.profile-menu-wrap'); if(profileWrap && !profileWrap.contains(e.target)) closeProfileMenu();
      const searchWrap=document.querySelector('#nav-search-wrap'); if(searchWrap && !searchWrap.contains(e.target)) hideSearchPopover();
      if(!e.target.closest('.action-menu-wrap')) $$('.action-menu').forEach(m=>m.classList.remove('open'));
    });
  }

  function enterApp(){ showApp(); renderNavUser(); updateNotifDot(); go('dashboard'); startHeroAuto(); }

  async function init(){
    await ensureAccounts();
    bindEvents();
    saveData();
    const restored = restoreSession();
    if(restored) enterApp(); else showLogin();
  }

  if(document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();
