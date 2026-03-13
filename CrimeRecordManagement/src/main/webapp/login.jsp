<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>CRMS - Officer Login</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<style>

* { box-sizing: border-box; margin: 0; padding: 0; }

body {
    min-height: 100vh;
    background: #060d1a;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    display: flex;
    align-items: center;
    justify-content: center;
    position: relative;
    overflow: hidden;
}

/* Subtle background grid pattern */
body::before {
    content: '';
    position: absolute;
    inset: 0;
    background-image:
        linear-gradient(rgba(99,102,241,0.04) 1px, transparent 1px),
        linear-gradient(90deg, rgba(99,102,241,0.04) 1px, transparent 1px);
    background-size: 40px 40px;
    pointer-events: none;
}

/* Glowing orbs in background */
body::after {
    content: '';
    position: absolute;
    width: 600px; height: 600px;
    background: radial-gradient(circle, rgba(99,102,241,0.08) 0%, transparent 70%);
    top: -100px; left: -100px;
    pointer-events: none;
}

.orb-right {
    position: absolute;
    width: 500px; height: 500px;
    background: radial-gradient(circle, rgba(239,68,68,0.07) 0%, transparent 70%);
    bottom: -100px; right: -100px;
    pointer-events: none;
}

/* ── Main wrapper ── */
.login-wrapper {
    position: relative;
    z-index: 10;
    display: flex;
    width: 900px;
    min-height: 520px;
    border-radius: 20px;
    overflow: hidden;
    box-shadow:
        0 0 0 1px rgba(255,255,255,0.06),
        0 32px 80px rgba(0,0,0,0.7);
}

/* ── Left Panel ── */
.login-left {
    flex: 1;
    background: linear-gradient(160deg, #0f1f3d 0%, #0a1628 60%, #060d1a 100%);
    padding: 52px 44px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    border-right: 1px solid rgba(255,255,255,0.06);
    position: relative;
    overflow: hidden;
}

/* Decorative corner lines */
.login-left::before {
    content: '';
    position: absolute;
    top: 0; left: 0;
    width: 100%; height: 3px;
    background: linear-gradient(90deg, transparent, #ef4444, #6366f1, transparent);
}

.logo-area {
    display: flex;
    align-items: center;
    gap: 16px;
    margin-bottom: 36px;
}

.logo-svg { width: 60px; height: auto; flex-shrink: 0; }

.logo-text-wrap { line-height: 1.2; }
.logo-title {
    font-size: 18px; font-weight: 800; color: #fff;
    letter-spacing: 1.5px; text-transform: uppercase;
}
.logo-subtitle {
    font-size: 10px; color: #475569;
    letter-spacing: 2px; text-transform: uppercase;
    font-weight: 500; margin-top: 2px;
}

.left-tagline {
    font-size: 26px;
    font-weight: 700;
    color: #fff;
    line-height: 1.35;
    margin-bottom: 14px;
}
.left-tagline span { color: #ef4444; }

.left-desc {
    font-size: 13px;
    color: #475569;
    line-height: 1.75;
    margin-bottom: 32px;
}

.feature-list { list-style: none; margin: 0; padding: 0; }
.feature-list li {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 9px 0;
    border-bottom: 1px solid rgba(255,255,255,0.04);
    font-size: 13px;
    color: #64748b;
}
.feature-list li:last-child { border-bottom: none; }
.feature-dot {
    width: 6px; height: 6px;
    border-radius: 50%;
    background: #6366f1;
    flex-shrink: 0;
}

.left-footer {
    font-size: 11px;
    color: #1e293b;
    margin-top: 36px;
    letter-spacing: 0.5px;
}

/* ── Right Panel ── */
.login-right {
    width: 380px;
    background: #0d1526;
    padding: 52px 44px;
    display: flex;
    flex-direction: column;
    justify-content: center;
}

.login-right .access-label {
    font-size: 10px;
    font-weight: 700;
    letter-spacing: 2.5px;
    text-transform: uppercase;
    color: #ef4444;
    margin-bottom: 10px;
    display: flex;
    align-items: center;
    gap: 8px;
}
.access-label::before {
    content: '';
    display: inline-block;
    width: 20px; height: 2px;
    background: #ef4444;
    border-radius: 2px;
}

.login-right h2 {
    font-size: 24px;
    font-weight: 700;
    color: #f1f5f9;
    margin-bottom: 6px;
}
.login-right .sub {
    font-size: 13px;
    color: #334155;
    margin-bottom: 36px;
}

.field-group { margin-bottom: 20px; }
.field-group label {
    display: block;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 1px;
    color: #475569;
    margin-bottom: 8px;
}
.field-group input {
    width: 100%;
    background: #0f1f3d;
    border: 1.5px solid #1e293b;
    border-radius: 10px;
    padding: 13px 16px;
    font-size: 14px;
    color: #e2e8f0;
    transition: border-color 0.2s, box-shadow 0.2s;
}
.field-group input::placeholder { color: #1e3a5f; }
.field-group input:focus {
    outline: none;
    border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.15);
    background: #0f1f3d;
}

.btn-login {
    width: 100%;
    background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%);
    color: white;
    border: none;
    border-radius: 10px;
    padding: 14px;
    font-size: 14px;
    font-weight: 700;
    cursor: pointer;
    transition: opacity 0.2s, transform 0.15s;
    letter-spacing: 0.5px;
    margin-top: 6px;
    position: relative;
    overflow: hidden;
}
.btn-login::after {
    content: '';
    position: absolute;
    inset: 0;
    background: linear-gradient(135deg, rgba(255,255,255,0.1), transparent);
    opacity: 0;
    transition: opacity 0.2s;
}
.btn-login:hover { opacity: 0.92; transform: translateY(-1px); }
.btn-login:hover::after { opacity: 1; }
.btn-login:active { transform: translateY(0); }

.error-box {
    background: rgba(239,68,68,0.08);
    border: 1px solid rgba(239,68,68,0.25);
    border-radius: 10px;
    padding: 12px 16px;
    margin-top: 16px;
    display: flex;
    align-items: center;
    gap: 10px;
}
.error-box .err-dot {
    width: 8px; height: 8px;
    background: #ef4444;
    border-radius: 50%;
    flex-shrink: 0;
}
.error-box span {
    font-size: 13px;
    color: #fca5a5;
}

.login-right-footer {
    margin-top: 28px;
    padding-top: 20px;
    border-top: 1px solid #0f1e35;
    font-size: 11px;
    color: #1e293b;
    text-align: center;
    letter-spacing: 0.5px;
}

</style>
</head>
<body>

<div class="orb-right"></div>

<div class="login-wrapper">

    <!-- ── LEFT PANEL ── -->
    <div class="login-left">

        <!-- Logo -->
        <div>
            <div class="logo-area">
                <!-- Inline SVG Shield Logo -->
                <svg class="logo-svg" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 140">
                    <defs>
                        <linearGradient id="sg" x1="0%" y1="0%" x2="100%" y2="100%">
                            <stop offset="0%" style="stop-color:#1e3a5f"/>
                            <stop offset="100%" style="stop-color:#0a1628"/>
                        </linearGradient>
                        <linearGradient id="rg" x1="0%" y1="0%" x2="100%" y2="0%">
                            <stop offset="0%" style="stop-color:#ef4444"/>
                            <stop offset="100%" style="stop-color:#dc2626"/>
                        </linearGradient>
                    </defs>

                    <!-- Outer shield -->
                    <path d="M60 4 L112 24 L112 72 Q112 108 60 132 Q8 108 8 72 L8 24 Z"
                          fill="url(#sg)" stroke="#2d4f7a" stroke-width="1.5"/>

                    <!-- Red accent band -->
                    <path d="M8 57 L112 57 L112 66 L8 66 Z" fill="url(#rg)" opacity="0.95"/>

                    <!-- Inner shield ring -->
                    <path d="M60 16 L100 30 L100 70 Q100 98 60 116 Q20 98 20 70 L20 30 Z"
                          fill="none" stroke="#1e3a5f" stroke-width="1.2" opacity="0.7"/>

                    <!-- Star badge circle -->
                    <circle cx="60" cy="41" r="15" fill="none" stroke="#ef4444" stroke-width="1.2" opacity="0.6"/>

                    <!-- Star -->
                    <polygon
                        points="60,29 63.1,38.1 72.6,38.1 65.2,43.9 68.3,53 60,47.2 51.7,53 54.8,43.9 47.4,38.1 56.9,38.1"
                        fill="#ef4444"/>

                    <!-- CRMS text -->
                    <text x="60" y="80" text-anchor="middle"
                          font-family="Segoe UI, Arial, sans-serif"
                          font-size="13" font-weight="800"
                          fill="#ffffff" letter-spacing="3">CRMS</text>

                    <!-- Sub text -->
                    <text x="60" y="95" text-anchor="middle"
                          font-family="Segoe UI, Arial, sans-serif"
                          font-size="5.5" fill="#475569" letter-spacing="1.5">CRIME RECORD SYSTEM</text>

                    <!-- Top corner dots -->
                    <circle cx="34" cy="17" r="2" fill="#ef4444" opacity="0.4"/>
                    <circle cx="86" cy="17" r="2" fill="#ef4444" opacity="0.4"/>
                    <line x1="38" y1="17" x2="56" y2="17" stroke="#1e3a5f" stroke-width="0.8"/>
                    <line x1="64" y1="17" x2="82" y2="17" stroke="#1e3a5f" stroke-width="0.8"/>
                </svg>

                <div class="logo-text-wrap">
                    <div class="logo-title">Crime Record</div>
                    <div class="logo-subtitle">Management System</div>
                </div>
            </div>

            <div class="left-tagline">
                Secure Access to<br>
                <span>Criminal Records</span>
            </div>

            <div class="left-desc">
                Authorized law enforcement personnel only.<br>
                All sessions are monitored and logged for security.
            </div>

            <ul class="feature-list">
                <li><span class="feature-dot"></span> Centralized crime record database</li>
                <li><span class="feature-dot"></span> Full criminal profile &amp; case history</li>
                <li><span class="feature-dot"></span> Incident date, time &amp; location tracking</li>
                <li><span class="feature-dot"></span> Evidence and officer assignment records</li>
                <li><span class="feature-dot" style="background:#ef4444;"></span> Restricted — authorized access only</li>
            </ul>
        </div>

        <div class="left-footer">
          
        </div>

    </div>

    <!-- ── RIGHT PANEL ── -->
    <div class="login-right">

        <div class="access-label">Restricted Access</div>

        <h2>Officer Sign In</h2>
        <p class="sub">Enter your credentials to access the system</p>

        <form action="LoginServlet" method="post">

            <div class="field-group">
                <label>Username</label>
                <input type="text" name="username" placeholder="Enter your username" required autofocus>
            </div>

            <div class="field-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="Enter your password" required>
            </div>

            <button type="submit" class="btn-login">Sign In to CRMS</button>

        </form>

        <% if (request.getParameter("error") != null) { %>
        <div class="error-box">
            <div class="err-dot"></div>
            <span>Invalid username or password. Please try again.</span>
        </div>
        <% } %>

        <% if ("1".equals(request.getParameter("success"))) { %>
        <div style="background:rgba(34,197,94,0.08); border:1px solid rgba(34,197,94,0.25); border-radius:10px; padding:12px 16px; margin-top:16px; display:flex; align-items:center; gap:10px;">
            <div style="width:8px;height:8px;background:#22c55e;border-radius:50%;flex-shrink:0;"></div>
            <span style="font-size:13px;color:#86efac;">Account created successfully! Please sign in.</span>
        </div>
        <% } %>

        <div style="margin-top:20px; padding-top:18px; border-top:1px solid #0f1e35; text-align:center; font-size:13px; color:#334155;">
            <a href="forgotPassword.jsp" style="color:#f59e0b; font-weight:600; text-decoration:none;">Forgot Password?</a>
            &nbsp;&nbsp;|&nbsp;&nbsp;
            New officer? <a href="signup.jsp" style="color:#6366f1; font-weight:600; text-decoration:none;">Create Account</a>
        </div>

        <div class="login-right-footer">
            Unauthorized access is strictly prohibited and punishable by law.
        </div>

    </div>

</div>

</body>
</html>
