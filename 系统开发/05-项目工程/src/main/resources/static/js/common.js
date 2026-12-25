/* 公共脚本：统一请求封装、Toast、模态框、工具函数 */
const API = '/user';

/**
 * 统一请求：与后端 @RequestParam 约定一致，用 application/x-www-form-urlencoded 提交
 * 返回 Result 对象；code=509 自动跳登录页
 */
async function api(path, params = {}, method = 'GET') {
    const upper = method.toUpperCase();
    let url = API + path;
    const options = { method: upper, credentials: 'same-origin', headers: {} };
    const query = new URLSearchParams();
    Object.entries(params || {}).forEach(([k, v]) => {
        if (v !== undefined && v !== null) query.append(k, String(v));
    });
    if (upper === 'GET') {
        const s = query.toString();
        if (s) url += '?' + s;
    } else {
        options.headers['Content-Type'] = 'application/x-www-form-urlencoded;charset=UTF-8';
        options.body = query.toString();
    }
    let data;
    try {
        const resp = await fetch(url, options);
        data = await resp.json();
    } catch (e) {
        toast('网络异常，请确认服务已启动', 'error');
        throw e;
    }
    if (data.code === 509) {
        toast('登录已失效，正在跳转登录页', 'error');
        setTimeout(() => { location.href = 'index.html'; }, 800);
        throw new Error('notLogin');
    }
    return data;
}

/* ---------- Toast ---------- */
function toast(message, type = 'success') {
    let box = document.querySelector('.toast-container');
    if (!box) {
        box = document.createElement('div');
        box.className = 'toast-container';
        document.body.appendChild(box);
    }
    const el = document.createElement('div');
    el.className = 'toast' + (type === 'error' ? ' error' : '');
    el.innerHTML = '<span class="t-icon">' + (type === 'error' ? '⚠' : '✓') + '</span><span>' + escapeHtml(message) + '</span>';
    box.appendChild(el);
    setTimeout(() => {
        el.classList.add('hide');
        setTimeout(() => el.remove(), 260);
    }, 2600);
}

/* ---------- 模态框 ---------- */
function openModal(id) { document.getElementById(id).classList.add('show'); }
function closeModal(id) { document.getElementById(id).classList.remove('show'); }
function initModalClose() {
    document.querySelectorAll('.modal-overlay').forEach(overlay => {
        overlay.addEventListener('click', e => { if (e.target === overlay) overlay.classList.remove('show'); });
    });
}

/* ---------- 工具 ---------- */
function escapeHtml(s) {
    if (s === null || s === undefined) return '';
    return String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}
function formatDate(s) {
    if (!s) return '-';
    return String(s).replace('T', ' ').slice(0, 16);
}
function avatarColor(name) {
    const palette = ['#6366f1', '#06b6d4', '#8b5cf6', '#f59e0b', '#ec4899', '#10b981', '#3b82f6'];
    let n = 0;
    for (const ch of String(name || '')) n += ch.charCodeAt(0);
    return palette[n % palette.length];
}
function val(id) { const el = document.getElementById(id); return el ? el.value.trim() : ''; }
function setVal(id, v) { const el = document.getElementById(id); if (el) el.value = v === null || v === undefined ? '' : v; }

document.addEventListener('DOMContentLoaded', initModalClose);
