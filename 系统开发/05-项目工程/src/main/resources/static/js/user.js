/* 用户管理页：统计、分页检索、新增、修改、删除、退出（作业 1 / 2 / 3 的前端部分） */
const state = {
    pageNum: 1,
    pageSize: 5,
    keyword: '',
    sex: '',
    formMode: 'add',   // add | edit
    currentList: [],
    deleteTarget: null
};

document.addEventListener('DOMContentLoaded', () => {
    bindEvents();
    loadCurrentUser();
    loadStats();
    loadPage();
});

function bindEvents() {
    document.querySelectorAll('[data-close]').forEach(btn => {
        btn.addEventListener('click', () => closeModal(btn.dataset.close));
    });
    document.getElementById('logoutBtn').addEventListener('click', async () => {
        await api('/logout', {}, 'POST');
        location.href = 'index.html';
    });
    document.getElementById('addBtn').addEventListener('click', () => openForm('add'));
    document.getElementById('searchBtn').addEventListener('click', () => {
        state.keyword = val('keyword');
        state.sex = val('sexFilter');
        state.pageNum = 1;
        loadPage();
    });
    document.getElementById('resetBtn').addEventListener('click', () => {
        setVal('keyword', ''); setVal('sexFilter', '');
        state.keyword = ''; state.sex = ''; state.pageNum = 1;
        loadPage();
    });
    document.getElementById('keyword').addEventListener('keydown', e => {
        if (e.key === 'Enter') document.getElementById('searchBtn').click();
    });
    document.getElementById('sexFilter').addEventListener('change', () => {
        document.getElementById('searchBtn').click();
    });
    document.getElementById('userTableBody').addEventListener('click', e => {
        const btn = e.target.closest('button[data-action]');
        if (!btn) return;
        const username = btn.dataset.username;
        if (btn.dataset.action === 'edit') openForm('edit', username);
        if (btn.dataset.action === 'delete') openDelete(username);
    });
    document.getElementById('pageBtns').addEventListener('click', e => {
        const btn = e.target.closest('button[data-page]');
        if (!btn || btn.disabled) return;
        state.pageNum = Number(btn.dataset.page);
        loadPage();
    });
    document.getElementById('saveBtn').addEventListener('click', saveForm);
    document.getElementById('confirmDeleteBtn').addEventListener('click', confirmDelete);
}

/* ---------- 当前用户 & 统计 ---------- */
async function loadCurrentUser() {
    const r = await api('/info');
    if (r.code === 200) document.getElementById('currentUser').textContent = r.data.username;
}

async function loadStats() {
    const r = await api('/list');
    if (r.code !== 200) return;
    const list = r.data || [];
    const male = list.filter(u => u.sex === '男').length;
    const female = list.filter(u => u.sex === '女').length;
    const ages = list.filter(u => u.age !== null && u.age !== undefined).map(u => Number(u.age));
    const avg = ages.length ? (ages.reduce((a, b) => a + b, 0) / ages.length).toFixed(1) : '-';
    document.getElementById('statTotal').textContent = list.length;
    document.getElementById('statMale').textContent = male;
    document.getElementById('statFemale').textContent = female;
    document.getElementById('statAvg').textContent = avg;
}

/* ---------- 分页列表 ---------- */
async function loadPage() {
    const tbody = document.getElementById('userTableBody');
    tbody.innerHTML = '<tr><td colspan="7" class="loading-row">加载中...</td></tr>';
    const r = await api('/page', {
        pageNum: state.pageNum, pageSize: state.pageSize,
        keyword: state.keyword, sex: state.sex
    });
    if (r.code !== 200) {
        toast(r.message, 'error');
        tbody.innerHTML = '<tr><td colspan="7"><div class="empty-state">加载失败，请稍后重试</div></td></tr>';
        return;
    }
    const page = r.data;
    if (page.totalPages > 0 && state.pageNum > page.totalPages) {
        state.pageNum = page.totalPages;
        return loadPage();
    }
    state.currentList = page.list || [];
    renderTable(state.currentList);
    renderPagination(page);
}

function renderTable(list) {
    const tbody = document.getElementById('userTableBody');
    if (!list.length) {
        tbody.innerHTML = '<tr><td colspan="7"><div class="empty-state"><div class="icon">□</div>没有符合条件的用户，换个条件试试</div></td></tr>';
        return;
    }
    tbody.innerHTML = list.map(u => {
        const name = escapeHtml(u.username || '');
        const sexBadge = u.sex === '男' ? '<span class="badge male">男</span>'
            : u.sex === '女' ? '<span class="badge female">女</span>'
            : '<span class="badge gray">未填写</span>';
        return `<tr>
            <td><div class="user-cell"><span class="avatar" style="background:${avatarColor(u.username)}">${escapeHtml((u.username || '?').charAt(0).toUpperCase())}</span><b>${name}</b></div></td>
            <td>${u.age === null || u.age === undefined ? '<span class="muted">-</span>' : escapeHtml(u.age)}</td>
            <td>${sexBadge}</td>
            <td>${u.phone ? escapeHtml(u.phone) : '<span class="muted">-</span>'}</td>
            <td>${u.email ? escapeHtml(u.email) : '<span class="muted">-</span>'}</td>
            <td class="muted">${formatDate(u.createTime)}</td>
            <td><div class="op-group" style="justify-content:flex-end">
                <button class="btn btn-ghost btn-sm" data-action="edit" data-username="${name}">修改</button>
                <button class="btn btn-danger btn-sm" data-action="delete" data-username="${name}">删除</button>
            </div></td>
        </tr>`;
    }).join('');
}

function renderPagination(page) {
    const total = page.total, totalPages = page.totalPages, cur = page.pageNum;
    document.getElementById('pageInfo').textContent =
        `共 ${total} 条记录 · 第 ${totalPages ? cur : 0} / ${totalPages} 页`;
    let html = `<button class="page-btn" data-page="${cur - 1}" ${cur <= 1 ? 'disabled' : ''}>上一页</button>`;
    const start = Math.max(1, cur - 2);
    const end = Math.min(totalPages, start + 4);
    for (let i = start; i <= end; i++) {
        html += `<button class="page-btn ${i === cur ? 'active' : ''}" data-page="${i}">${i}</button>`;
    }
    html += `<button class="page-btn" data-page="${cur + 1}" ${cur >= totalPages ? 'disabled' : ''}>下一页</button>`;
    document.getElementById('pageBtns').innerHTML = html;
}

/* ---------- 新增 / 修改（作业 1 + 作业 2） ---------- */
function openForm(mode, username) {
    state.formMode = mode;
    document.getElementById('userForm').reset();
    document.getElementById('formError').textContent = '';
    const usernameInput = document.getElementById('fUsername');
    const passwordField = document.getElementById('passwordField');

    if (mode === 'add') {
        document.getElementById('formTitle').textContent = '新增用户';
        usernameInput.disabled = false;
        passwordField.style.display = '';
        setVal('fUsername', ''); setVal('fPassword', '');
        setVal('fAge', ''); setVal('fSex', ''); setVal('fPhone', ''); setVal('fEmail', '');
    } else {
        // 作业 1：修改前把该行数据回填到表单
        const u = state.currentList.find(x => x.username === username);
        if (!u) { toast('未找到该用户，请刷新后重试', 'error'); return; }
        document.getElementById('formTitle').textContent = '修改用户信息';
        usernameInput.disabled = true;                 // username 为定位键，不可修改
        passwordField.style.display = 'none';          // 不涉及密码修改（文档 1.4.2）
        setVal('fUsername', u.username);
        setVal('fAge', u.age); setVal('fSex', u.sex);
        setVal('fPhone', u.phone); setVal('fEmail', u.email);
    }
    openModal('formModal');
}

async function saveForm() {
    const err = document.getElementById('formError');
    err.textContent = '';
    const params = {
        username: val('fUsername'),
        age: val('fAge'), sex: val('fSex'), phone: val('fPhone'), email: val('fEmail')
    };
    if (!params.username) { err.textContent = '用户名不能为空'; return; }
    if (state.formMode === 'add') {
        params.password = val('fPassword');
        if (!params.password) { err.textContent = '密码不能为空'; return; }
    }
    const btn = document.getElementById('saveBtn');
    btn.disabled = true;
    try {
        const path = state.formMode === 'add' ? '/add' : '/update';
        const r = await api(path, params, 'POST');
        if (r.code === 200) {
            toast(state.formMode === 'add' ? '新增用户成功' : '修改用户信息成功');
            closeModal('formModal');
            loadStats();
            loadPage();
        } else {
            err.textContent = r.message;
            toast(r.message, 'error');
        }
    } catch (ex) {
        // 统一处理
    } finally {
        btn.disabled = false;
    }
}

/* ---------- 删除 ---------- */
function openDelete(username) {
    state.deleteTarget = username;
    document.getElementById('deleteName').textContent = username;
    openModal('deleteModal');
}

async function confirmDelete() {
    if (!state.deleteTarget) return;
    const btn = document.getElementById('confirmDeleteBtn');
    btn.disabled = true;
    try {
        const r = await api('/delete', { username: state.deleteTarget }, 'POST');
        if (r.code === 200) {
            toast('删除成功');
            closeModal('deleteModal');
            state.deleteTarget = null;
            loadStats();
            loadPage();
        } else {
            toast(r.message, 'error');
        }
    } catch (ex) {
        // 统一处理
    } finally {
        btn.disabled = false;
    }
}
