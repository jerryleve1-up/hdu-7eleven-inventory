document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('registerForm');
    const err = document.getElementById('formError');
    const btn = document.getElementById('submitBtn');

    form.addEventListener('submit', async e => {
        e.preventDefault();
        err.textContent = '';
        const username = val('username'), password = val('password'), confirmPassword = val('confirmPassword');
        if (!username || !password) { err.textContent = '用户名和密码不能为空'; return; }
        if (password !== confirmPassword) { err.textContent = '两次输入的密码不一致'; return; }

        const params = {
            username, password,
            age: val('age'), sex: val('sex'), phone: val('phone'), email: val('email')
        };
        btn.disabled = true;
        btn.textContent = '注册中...';
        try {
            const r = await api('/register', params, 'POST');
            if (r.code === 200) {
                toast('注册成功，请登录');
                setTimeout(() => { location.href = 'index.html'; }, 700);
            } else {
                err.textContent = r.code === 504 ? '该用户名已存在' : r.message;
                toast(r.message, 'error');
            }
        } catch (ex) {
            // 统一处理
        } finally {
            btn.disabled = false;
            btn.textContent = '注 册';
        }
    });
});
