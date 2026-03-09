<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="Login" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Login – ATS Portal</title>
    <meta name="description" content="Login to the ATS HR Recruitment Portal" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet" />
    <style>
        :root { --primary: #2563eb; --secondary: #7c3aed; --font: 'Inter', sans-serif; }
        * { box-sizing: border-box; }
        body {
            font-family: var(--font);
            min-height: 100vh;
            display: flex;
            background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 50%, #0f172a 100%);
            overflow: hidden;
        }
        /* Animated background particles */
        .bg-particles {
            position: fixed; inset: 0; z-index: 0; overflow: hidden;
        }
        .particle {
            position: absolute; border-radius: 50%;
            background: rgba(37,99,235,.15);
            animation: floatUp linear infinite;
        }
        @keyframes floatUp {
            0%   { transform: translateY(110vh) scale(0); opacity: 0; }
            10%  { opacity: 1; }
            90%  { opacity: .6; }
            100% { transform: translateY(-10vh) scale(1); opacity: 0; }
        }

        /* Left panel */
        .login-left {
            flex: 1;
            display: flex; flex-direction: column;
            justify-content: center; align-items: flex-start;
            padding: 4rem;
            position: relative; z-index: 1;
        }
        .login-left .brand-badge {
            background: rgba(37,99,235,.2);
            border: 1px solid rgba(37,99,235,.4);
            border-radius: 999px;
            padding: .4rem 1rem;
            color: #93c5fd;
            font-size: .8rem; font-weight: 600; letter-spacing: .05em;
            margin-bottom: 2rem;
            display: inline-block;
        }
        .login-left h1 {
            color: #fff; font-size: 3rem; font-weight: 800;
            line-height: 1.1; margin-bottom: 1.5rem;
        }
        .login-left h1 span { background: linear-gradient(135deg, #60a5fa, #a78bfa); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        .login-left p { color: #94a3b8; font-size: 1rem; max-width: 400px; }
        .feature-list { list-style: none; padding: 0; margin-top: 2rem; }
        .feature-list li { color: #94a3b8; font-size: .875rem; display: flex; align-items: center; gap: .75rem; margin-bottom: .6rem; }
        .feature-list li .fi { width: 20px; height: 20px; background: rgba(37,99,235,.2); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: #60a5fa; font-size: .6rem; flex-shrink: 0; }

        /* Right panel */
        .login-right {
            width: 480px; min-height: 100vh;
            background: #fff;
            display: flex; flex-direction: column; justify-content: center;
            padding: 3rem;
            position: relative; z-index: 1;
            box-shadow: -20px 0 60px rgba(0,0,0,.3);
        }
        .login-right .logo {
            width: 52px; height: 52px;
            background: var(--primary);
            border-radius: 14px;
            display: flex; align-items: center; justify-content: center;
            color: #fff; font-size: 1.4rem;
            margin-bottom: 1.5rem;
        }
        .login-right h2 { font-size: 1.6rem; font-weight: 800; color: #0f172a; margin-bottom: .25rem; }
        .login-right .subtitle { color: #64748b; font-size: .875rem; margin-bottom: 2rem; }

        .form-group { margin-bottom: 1.25rem; }
        .form-label { font-weight: 600; font-size: .82rem; color: #374151; margin-bottom: .4rem; display: block; }
        .input-wrapper { position: relative; }
        .input-wrapper i { position: absolute; left: .875rem; top: 50%; transform: translateY(-50%); color: #9ca3af; font-size: .875rem; pointer-events: none; }
        .input-wrapper .eye-btn { position: absolute; right: .875rem; top: 50%; transform: translateY(-50%); background: none; border: none; cursor: pointer; color: #9ca3af; font-size: .875rem; padding: 0; }
        .form-control {
            border: 1.5px solid #e5e7eb; border-radius: 10px;
            padding: .65rem .875rem .65rem 2.5rem;
            font-size: .9rem; width: 100%;
            transition: all .2s; font-family: var(--font);
        }
        .form-control:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(37,99,235,.12); }
        .form-control.is-invalid { border-color: #ef4444; }

        .btn-login {
            width: 100%; padding: .8rem;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: #fff; border: none; border-radius: 10px;
            font-size: .9rem; font-weight: 700; font-family: var(--font);
            cursor: pointer; transition: all .2s;
            display: flex; align-items: center; justify-content: center; gap: .5rem;
            margin-top: .5rem;
        }
        .btn-login:hover { opacity: .9; transform: translateY(-1px); box-shadow: 0 8px 24px rgba(37,99,235,.4); }
        .btn-login:active { transform: translateY(0); }

        .error-alert {
            background: #fef2f2; border: 1px solid #fca5a5;
            border-radius: 10px; padding: .8rem 1rem;
            color: #dc2626; font-size: .85rem;
            display: flex; align-items: center; gap: .5rem;
            margin-bottom: 1rem;
        }

        .role-hint {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 10px;
            padding: 1rem;
            margin-top: 1.5rem;
        }
        .role-hint h6 { color: #166534; font-size: .78rem; font-weight: 700; margin-bottom: .5rem; text-transform: uppercase; letter-spacing: .05em; }
        .role-hint .cred { display: flex; justify-content: space-between; font-size: .75rem; color: #374151; margin-bottom: .2rem; }
        .role-hint .cred span:last-child { font-family: monospace; color: #059669; font-weight: 600; }

        @media (max-width: 768px) {
            .login-left { display: none; }
            .login-right { width: 100%; }
        }
    </style>
</head>
<body>
    <div class="bg-particles" id="particles"></div>
    <div class="login-left">
        <span class="brand-badge"><i class="fas fa-circle me-1" style="font-size:.5rem"></i> ATS Portal v1.0</span>
        <h1>Hire Smarter,<br /><span>Grow Faster</span></h1>
        <p>A complete end-to-end recruitment management system that streamlines your entire hiring process.</p>
        <ul class="feature-list">
            <li><span class="fi"><i class="fas fa-check"></i></span> Manage job requirements & approvals</li>
            <li><span class="fi"><i class="fas fa-check"></i></span> Source & track candidates with resume parsing</li>
            <li><span class="fi"><i class="fas fa-check"></i></span> Schedule multi-round interviews</li>
            <li><span class="fi"><i class="fas fa-check"></i></span> Generate & send offer letters</li>
            <li><span class="fi"><i class="fas fa-check"></i></span> End-to-end recruitment analytics</li>
        </ul>
    </div>

    <div class="login-right">
        <div class="logo"><i class="fas fa-users-cog"></i></div>
        <h2>Welcome back</h2>
        <p class="subtitle">Sign in to your ATS account to continue</p>

        <form method="post" runat="server" id="loginForm">
            <asp:HiddenField ID="hfError" runat="server" />
            <div id="errorAlert" class="error-alert" style="display:none;">
                <i class="fas fa-exclamation-circle"></i>
                <span id="errorMsg">Invalid credentials.</span>
            </div>

            <div class="form-group">
                <label class="form-label" for="txtUsername">Username</label>
                <div class="input-wrapper">
                    <i class="fas fa-user"></i>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter your username" />
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="txtPassword">Password</label>
                <div class="input-wrapper">
                    <i class="fas fa-lock"></i>
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter your password" />
                    <button type="button" class="eye-btn" id="eyeBtn"><i class="fas fa-eye" id="eyeIcon"></i></button>
                </div>
            </div>

            <asp:Button ID="btnLogin" runat="server" Text="" CssClass="btn-login" OnClick="btnLogin_Click" />
        </form>

        <div class="role-hint">
            <h6><i class="fas fa-key me-1"></i> Demo Credentials</h6>
            <div class="cred"><span>Admin</span><span>admin / Admin@123</span></div>
            <div class="cred"><span>HR Manager</span><span>hrmanager / Admin@123</span></div>
            <div class="cred"><span>HR Recruiter</span><span>recruiter1 / Admin@123</span></div>
            <div class="cred"><span>Interviewer</span><span>interviewer1 / Admin@123</span></div>
            <div class="cred"><span>Dept Head</span><span>depthead / Admin@123</span></div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script>
        // Generate particles
        (function () {
            var container = document.getElementById('particles');
            for (var i = 0; i < 18; i++) {
                var p = document.createElement('div');
                p.className = 'particle';
                var size = Math.random() * 80 + 20;
                p.style.cssText = 'width:' + size + 'px;height:' + size + 'px;left:' + Math.random() * 60 + '%' +
                    ';animation-duration:' + (Math.random() * 15 + 8) + 's' +
                    ';animation-delay:' + (Math.random() * 10) + 's';
                container.appendChild(p);
            }
        })();

        // Eye toggle
        document.getElementById('eyeBtn').addEventListener('click', function () {
            var pwd = document.querySelector('[id$="txtPassword"]');
            var icon = document.getElementById('eyeIcon');
            if (pwd.type === 'password') { pwd.type = 'text'; icon.className = 'fas fa-eye-slash'; }
            else { pwd.type = 'password'; icon.className = 'fas fa-eye'; }
        });

        // Show error if server sent one
        $(document).ready(function () {
            var err = $('[id$="hfError"]').val();
            if (err) {
                $('#errorMsg').text(err);
                $('#errorAlert').show();
            }
            // Style the login btn
            var btn = $('[id$="btnLogin"]');
            btn.html('<i class="fas fa-sign-in-alt"></i> Sign In');
        });

        // Click demo credentials
        $('.role-hint .cred').css('cursor', 'pointer').on('click', function () {
            var parts = $(this).find('span:last').text().split(' / ');
            $('[id$="txtUsername"]').val(parts[0]);
            $('[id$="txtPassword"]').val(parts[1]);
        });
    </script>
</body>
</html>
