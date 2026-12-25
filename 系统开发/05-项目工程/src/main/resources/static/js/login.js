document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('loginForm');
    const err = document.getElementById('formError');
    const btn = document.getElementById('submitBtn');

    form.addEventListener('submit', async e => {
        e.preventDefault();
        err.textContent = '';
        const username = val('username');
        const password = val('password');
        if (!username || !password) {
            err.textContent = '请输入用户名和密码';
            return;
        }
        btn.disabled = true;
        btn.textContent = '登录中...';
        try {
            const r = await api('/login', { username, password }, 'POST');
            if (r.code === 200) {
                toast('登录成功，正在进入系统');
                setTimeout(() => { location.href = 'user.html'; }, 450);
            } else {
                err.textContent = r.code === 501 ? '用户名或密码错误' : r.message;
                toast(r.message, 'error');
            }
        } catch (ex) {
            // 网络异常 / 未登录跳转已由 api 统一处理
        } finally {
            btn.disabled = false;
            btn.textContent = '登 录';
        }
    });
});
