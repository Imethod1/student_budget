<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Student Budget Manager — App UI Mockup</title>

<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600;700\&family=Fraunces:wght@700;900\&display=swap" rel="stylesheet">

<style>

&nbsp; :root {

&nbsp;   --bg: #0d0f14;

&nbsp;   --surface: #161a22;

&nbsp;   --surface2: #1e2330;

&nbsp;   --border: #2a3044;

&nbsp;   --accent: #4ade80;

&nbsp;   --accent2: #22d3ee;

&nbsp;   --warn: #fbbf24;

&nbsp;   --danger: #f87171;

&nbsp;   --text: #e8eaf0;

&nbsp;   --muted: #6b7590;

&nbsp;   --phone-w: 340px;

&nbsp;   --phone-h: 680px;

&nbsp; }



&nbsp; \* { margin: 0; padding: 0; box-sizing: border-box; }



&nbsp; body {

&nbsp;   background: var(--bg);

&nbsp;   font-family: 'DM Sans', sans-serif;

&nbsp;   color: var(--text);

&nbsp;   min-height: 100vh;

&nbsp;   overflow-x: hidden;

&nbsp; }



&nbsp; /\* ─── HEADER ─── \*/

&nbsp; .page-header {

&nbsp;   text-align: center;

&nbsp;   padding: 60px 20px 40px;

&nbsp;   position: relative;

&nbsp; }

&nbsp; .page-header::after {

&nbsp;   content: '';

&nbsp;   display: block;

&nbsp;   width: 80px;

&nbsp;   height: 3px;

&nbsp;   background: linear-gradient(90deg, var(--accent), var(--accent2));

&nbsp;   margin: 18px auto 0;

&nbsp;   border-radius: 2px;

&nbsp; }

&nbsp; .page-header h1 {

&nbsp;   font-family: 'Fraunces', serif;

&nbsp;   font-size: clamp(28px, 4vw, 48px);

&nbsp;   font-weight: 900;

&nbsp;   letter-spacing: -1px;

&nbsp;   background: linear-gradient(135deg, #fff 30%, var(--accent));

&nbsp;   -webkit-background-clip: text;

&nbsp;   -webkit-text-fill-color: transparent;

&nbsp;   background-clip: text;

&nbsp; }

&nbsp; .page-header p {

&nbsp;   color: var(--muted);

&nbsp;   font-size: 14px;

&nbsp;   margin-top: 8px;

&nbsp;   font-weight: 400;

&nbsp; }



&nbsp; /\* ─── GRID ─── \*/

&nbsp; .screens-grid {

&nbsp;   display: grid;

&nbsp;   grid-template-columns: repeat(auto-fit, minmax(360px, 1fr));

&nbsp;   gap: 48px 36px;

&nbsp;   max-width: 1400px;

&nbsp;   margin: 0 auto;

&nbsp;   padding: 20px 40px 80px;

&nbsp; }



&nbsp; /\* ─── SCREEN CARD ─── \*/

&nbsp; .screen-card {

&nbsp;   display: flex;

&nbsp;   flex-direction: column;

&nbsp;   align-items: center;

&nbsp;   gap: 20px;

&nbsp; }

&nbsp; .screen-label {

&nbsp;   text-align: center;

&nbsp; }

&nbsp; .screen-label .num {

&nbsp;   font-size: 11px;

&nbsp;   font-weight: 600;

&nbsp;   letter-spacing: 2px;

&nbsp;   color: var(--accent);

&nbsp;   text-transform: uppercase;

&nbsp; }

&nbsp; .screen-label h2 {

&nbsp;   font-family: 'Fraunces', serif;

&nbsp;   font-size: 20px;

&nbsp;   font-weight: 700;

&nbsp;   margin-top: 4px;

&nbsp; }

&nbsp; .screen-label p {

&nbsp;   font-size: 12px;

&nbsp;   color: var(--muted);

&nbsp;   margin-top: 4px;

&nbsp;   max-width: 280px;

&nbsp; }



&nbsp; /\* ─── PHONE FRAME ─── \*/

&nbsp; .phone {

&nbsp;   width: var(--phone-w);

&nbsp;   height: var(--phone-h);

&nbsp;   background: var(--surface);

&nbsp;   border-radius: 42px;

&nbsp;   border: 2px solid var(--border);

&nbsp;   box-shadow:

&nbsp;     0 0 0 6px #0a0c10,

&nbsp;     0 0 0 7px #2a3044,

&nbsp;     0 30px 80px rgba(0,0,0,0.6),

&nbsp;     inset 0 1px 0 rgba(255,255,255,0.06);

&nbsp;   position: relative;

&nbsp;   overflow: hidden;

&nbsp;   flex-shrink: 0;

&nbsp; }

&nbsp; .phone::before {

&nbsp;   content: '';

&nbsp;   position: absolute;

&nbsp;   top: 14px;

&nbsp;   left: 50%;

&nbsp;   transform: translateX(-50%);

&nbsp;   width: 90px;

&nbsp;   height: 26px;

&nbsp;   background: #0a0c10;

&nbsp;   border-radius: 14px;

&nbsp;   z-index: 100;

&nbsp; }

&nbsp; .phone-inner {

&nbsp;   width: 100%;

&nbsp;   height: 100%;

&nbsp;   overflow: hidden;

&nbsp;   border-radius: 40px;

&nbsp;   display: flex;

&nbsp;   flex-direction: column;

&nbsp; }



&nbsp; /\* ─── STATUS BAR ─── \*/

&nbsp; .status-bar {

&nbsp;   display: flex;

&nbsp;   justify-content: space-between;

&nbsp;   align-items: center;

&nbsp;   padding: 54px 22px 8px;

&nbsp;   font-size: 11px;

&nbsp;   font-weight: 600;

&nbsp;   color: var(--muted);

&nbsp;   flex-shrink: 0;

&nbsp; }

&nbsp; .status-icons { display: flex; gap: 5px; align-items: center; }

&nbsp; .status-dot { width: 14px; height: 8px; background: var(--text); border-radius: 2px; opacity: 0.6; }



&nbsp; /\* ─── SCROLL CONTENT ─── \*/

&nbsp; .phone-content {

&nbsp;   flex: 1;

&nbsp;   overflow-y: auto;

&nbsp;   overflow-x: hidden;

&nbsp;   padding: 0 16px 80px;

&nbsp;   scrollbar-width: none;

&nbsp; }

&nbsp; .phone-content::-webkit-scrollbar { display: none; }



&nbsp; /\* ─── BOTTOM NAV ─── \*/

&nbsp; .bottom-nav {

&nbsp;   position: absolute;

&nbsp;   bottom: 0;

&nbsp;   left: 0;

&nbsp;   right: 0;

&nbsp;   height: 68px;

&nbsp;   background: rgba(14, 17, 22, 0.96);

&nbsp;   border-top: 1px solid var(--border);

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: space-around;

&nbsp;   padding: 0 8px 12px;

&nbsp;   z-index: 50;

&nbsp;   backdrop-filter: blur(12px);

&nbsp; }

&nbsp; .nav-item {

&nbsp;   display: flex;

&nbsp;   flex-direction: column;

&nbsp;   align-items: center;

&nbsp;   gap: 3px;

&nbsp;   cursor: pointer;

&nbsp;   padding: 6px 12px;

&nbsp;   border-radius: 12px;

&nbsp; }

&nbsp; .nav-item.active { background: rgba(74,222,128,0.12); }

&nbsp; .nav-icon { font-size: 18px; }

&nbsp; .nav-text { font-size: 9px; font-weight: 600; color: var(--muted); }

&nbsp; .nav-item.active .nav-text { color: var(--accent); }



&nbsp; /\* ─── SHARED COMPONENTS ─── \*/

&nbsp; .section-title {

&nbsp;   font-size: 13px;

&nbsp;   font-weight: 700;

&nbsp;   color: var(--muted);

&nbsp;   letter-spacing: 1px;

&nbsp;   text-transform: uppercase;

&nbsp;   margin: 18px 0 10px;

&nbsp; }

&nbsp; .card {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 16px;

&nbsp;   padding: 14px;

&nbsp;   margin-bottom: 10px;

&nbsp; }

&nbsp; .badge {

&nbsp;   display: inline-flex;

&nbsp;   align-items: center;

&nbsp;   gap: 4px;

&nbsp;   padding: 3px 8px;

&nbsp;   border-radius: 6px;

&nbsp;   font-size: 10px;

&nbsp;   font-weight: 700;

&nbsp;   letter-spacing: 0.5px;

&nbsp; }

&nbsp; .badge-safe { background: rgba(74,222,128,0.15); color: var(--accent); }

&nbsp; .badge-warn { background: rgba(251,191,36,0.15); color: var(--warn); }

&nbsp; .badge-danger { background: rgba(248,113,113,0.15); color: var(--danger); }

&nbsp; .badge-info { background: rgba(34,211,238,0.15); color: var(--accent2); }



&nbsp; .pill-btn {

&nbsp;   display: inline-flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: center;

&nbsp;   border-radius: 12px;

&nbsp;   font-size: 12px;

&nbsp;   font-weight: 600;

&nbsp;   cursor: pointer;

&nbsp;   border: none;

&nbsp;   padding: 9px 16px;

&nbsp; }

&nbsp; .pill-btn-primary { background: var(--accent); color: #0d0f14; }

&nbsp; .pill-btn-ghost { background: var(--surface2); color: var(--text); border: 1px solid var(--border); }

&nbsp; .pill-btn-danger { background: rgba(248,113,113,0.15); color: var(--danger); border: 1px solid rgba(248,113,113,0.3); }



&nbsp; .input-field {

&nbsp;   background: var(--surface);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 10px;

&nbsp;   padding: 10px 12px;

&nbsp;   font-size: 13px;

&nbsp;   color: var(--text);

&nbsp;   width: 100%;

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: space-between;

&nbsp;   margin-bottom: 8px;

&nbsp; }

&nbsp; .input-label { font-size: 11px; color: var(--muted); margin-bottom: 4px; font-weight: 500; }



&nbsp; .progress-bar-wrap {

&nbsp;   height: 6px;

&nbsp;   background: var(--border);

&nbsp;   border-radius: 4px;

&nbsp;   overflow: hidden;

&nbsp;   margin-top: 6px;

&nbsp; }

&nbsp; .progress-fill { height: 100%; border-radius: 4px; }

&nbsp; .fill-safe { background: var(--accent); }

&nbsp; .fill-warn { background: var(--warn); }

&nbsp; .fill-danger { background: var(--danger); }



&nbsp; /\* ─── PAGE 1: SPLASH / ONBOARDING ─── \*/

&nbsp; .splash-bg {

&nbsp;   background: radial-gradient(ellipse at 50% 30%, rgba(74,222,128,0.12) 0%, transparent 65%);

&nbsp;   min-height: 100%;

&nbsp;   display: flex;

&nbsp;   flex-direction: column;

&nbsp;   align-items: center;

&nbsp;   padding: 20px 20px 20px;

&nbsp; }

&nbsp; .splash-logo {

&nbsp;   width: 64px;

&nbsp;   height: 64px;

&nbsp;   background: linear-gradient(135deg, var(--accent), var(--accent2));

&nbsp;   border-radius: 20px;

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: center;

&nbsp;   font-size: 30px;

&nbsp;   margin-top: 30px;

&nbsp;   box-shadow: 0 10px 40px rgba(74,222,128,0.3);

&nbsp; }

&nbsp; .splash-title {

&nbsp;   font-family: 'Fraunces', serif;

&nbsp;   font-size: 26px;

&nbsp;   font-weight: 900;

&nbsp;   text-align: center;

&nbsp;   margin-top: 18px;

&nbsp;   line-height: 1.15;

&nbsp; }

&nbsp; .splash-sub { font-size: 12px; color: var(--muted); text-align: center; margin-top: 8px; line-height: 1.6; }

&nbsp; .feature-row {

&nbsp;   display: flex;

&nbsp;   gap: 8px;

&nbsp;   width: 100%;

&nbsp;   margin-top: 28px;

&nbsp; }

&nbsp; .feature-chip {

&nbsp;   flex: 1;

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 10px 8px;

&nbsp;   text-align: center;

&nbsp;   font-size: 10px;

&nbsp;   color: var(--muted);

&nbsp;   font-weight: 500;

&nbsp; }

&nbsp; .feature-chip span { display: block; font-size: 18px; margin-bottom: 4px; }

&nbsp; .auth-btns { width: 100%; margin-top: 28px; display: flex; flex-direction: column; gap: 8px; }

&nbsp; .btn-full {

&nbsp;   width: 100%;

&nbsp;   padding: 13px;

&nbsp;   border-radius: 14px;

&nbsp;   font-size: 13px;

&nbsp;   font-weight: 700;

&nbsp;   border: none;

&nbsp;   cursor: pointer;

&nbsp; }

&nbsp; .btn-green { background: var(--accent); color: #0d0f14; }

&nbsp; .btn-outline { background: transparent; color: var(--text); border: 1px solid var(--border); }

&nbsp; .or-line { text-align: center; font-size: 11px; color: var(--muted); margin: 4px 0; }



&nbsp; /\* ─── PAGE 2: LOGIN / REGISTER ─── \*/

&nbsp; .login-header { padding-top: 10px; margin-bottom: 20px; }

&nbsp; .login-header h3 { font-family: 'Fraunces', serif; font-size: 22px; font-weight: 900; }

&nbsp; .login-header p { font-size: 12px; color: var(--muted); margin-top: 4px; }

&nbsp; .form-group { margin-bottom: 12px; }

&nbsp; .form-group label { display: block; font-size: 11px; font-weight: 600; color: var(--muted); margin-bottom: 5px; letter-spacing: 0.5px; text-transform: uppercase; }

&nbsp; .form-input {

&nbsp;   width: 100%;

&nbsp;   background: var(--surface);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 11px 14px;

&nbsp;   font-size: 13px;

&nbsp;   color: var(--text);

&nbsp;   font-family: 'DM Sans', sans-serif;

&nbsp; }

&nbsp; .form-input.focused { border-color: var(--accent); }

&nbsp; .forgot-link { text-align: right; font-size: 11px; color: var(--accent); font-weight: 600; margin-top: -6px; margin-bottom: 12px; }

&nbsp; .social-row { display: flex; gap: 8px; margin-top: 12px; }

&nbsp; .social-btn {

&nbsp;   flex: 1;

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 10px;

&nbsp;   font-size: 11px;

&nbsp;   font-weight: 600;

&nbsp;   color: var(--text);

&nbsp;   text-align: center;

&nbsp;   cursor: pointer;

&nbsp; }



&nbsp; /\* ─── PAGE 3: BUDGET SETUP WIZARD ─── \*/

&nbsp; .wizard-progress {

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   gap: 4px;

&nbsp;   margin-bottom: 20px;

&nbsp; }

&nbsp; .wizard-step {

&nbsp;   flex: 1;

&nbsp;   height: 3px;

&nbsp;   background: var(--border);

&nbsp;   border-radius: 2px;

&nbsp; }

&nbsp; .wizard-step.done { background: var(--accent); }

&nbsp; .wizard-step.active { background: linear-gradient(90deg, var(--accent), var(--accent2)); }

&nbsp; .step-label { font-size: 10px; color: var(--muted); margin-bottom: 4px; }

&nbsp; .step-title { font-family: 'Fraunces', serif; font-size: 18px; font-weight: 700; margin-bottom: 16px; }

&nbsp; .big-input {

&nbsp;   background: var(--surface);

&nbsp;   border: 2px solid var(--accent);

&nbsp;   border-radius: 14px;

&nbsp;   padding: 14px;

&nbsp;   font-size: 22px;

&nbsp;   font-weight: 700;

&nbsp;   color: var(--accent);

&nbsp;   width: 100%;

&nbsp;   text-align: center;

&nbsp;   font-family: 'Fraunces', serif;

&nbsp;   margin-bottom: 8px;

&nbsp; }

&nbsp; .helper-text { font-size: 11px; color: var(--muted); text-align: center; margin-bottom: 14px; }

&nbsp; .duration-pills { display: flex; gap: 6px; margin-bottom: 14px; flex-wrap: wrap; }

&nbsp; .dur-pill {

&nbsp;   padding: 7px 14px;

&nbsp;   border-radius: 20px;

&nbsp;   font-size: 11px;

&nbsp;   font-weight: 600;

&nbsp;   border: 1px solid var(--border);

&nbsp;   color: var(--muted);

&nbsp;   cursor: pointer;

&nbsp; }

&nbsp; .dur-pill.sel { background: rgba(74,222,128,0.15); border-color: var(--accent); color: var(--accent); }

&nbsp; .meal-row { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 6px; margin-bottom: 10px; }

&nbsp; .meal-box {

&nbsp;   background: var(--surface);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 10px;

&nbsp;   padding: 8px 6px;

&nbsp;   text-align: center;

&nbsp; }

&nbsp; .meal-box .meal-icon { font-size: 18px; }

&nbsp; .meal-box .meal-name { font-size: 9px; color: var(--muted); margin-top: 2px; font-weight: 600; text-transform: uppercase; }

&nbsp; .meal-box .meal-val { font-size: 11px; font-weight: 700; color: var(--accent); margin-top: 3px; }



&nbsp; /\* ─── PAGE 4: FEASIBILITY ─── \*/

&nbsp; .feasibility-header { text-align: center; padding: 10px 0 16px; }

&nbsp; .big-status-icon { font-size: 52px; margin-bottom: 8px; }

&nbsp; .feasibility-title { font-family: 'Fraunces', serif; font-size: 18px; font-weight: 900; }

&nbsp; .feasibility-sub { font-size: 12px; color: var(--muted); margin-top: 4px; line-height: 1.5; }

&nbsp; .compare-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin: 12px 0; }

&nbsp; .compare-box {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 12px;

&nbsp;   text-align: center;

&nbsp; }

&nbsp; .compare-box .c-label { font-size: 10px; color: var(--muted); font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }

&nbsp; .compare-box .c-val { font-size: 16px; font-weight: 700; font-family: 'Fraunces', serif; margin-top: 4px; }

&nbsp; .compare-box.ok .c-val { color: var(--accent); }

&nbsp; .compare-box.bad .c-val { color: var(--danger); }

&nbsp; .solution-item {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 12px;

&nbsp;   margin-bottom: 8px;

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   gap: 10px;

&nbsp; }

&nbsp; .sol-num {

&nbsp;   width: 26px;

&nbsp;   height: 26px;

&nbsp;   border-radius: 8px;

&nbsp;   background: rgba(74,222,128,0.15);

&nbsp;   color: var(--accent);

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: center;

&nbsp;   font-size: 11px;

&nbsp;   font-weight: 700;

&nbsp;   flex-shrink: 0;

&nbsp; }

&nbsp; .sol-text { font-size: 12px; line-height: 1.4; }

&nbsp; .sol-text strong { font-size: 12px; font-weight: 700; display: block; margin-bottom: 2px; }



&nbsp; /\* ─── PAGE 5: DASHBOARD ─── \*/

&nbsp; .dash-greeting { font-size: 13px; color: var(--muted); padding-top: 4px; }

&nbsp; .dash-greeting strong { color: var(--text); }

&nbsp; .big-balance {

&nbsp;   text-align: center;

&nbsp;   padding: 16px 0 10px;

&nbsp; }

&nbsp; .bal-label { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 1px; text-transform: uppercase; }

&nbsp; .bal-amount { font-family: 'Fraunces', serif; font-size: 38px; font-weight: 900; color: var(--text); margin-top: 4px; }

&nbsp; .bal-sub { font-size: 12px; color: var(--muted); margin-top: 4px; }

&nbsp; .weekly-card {

&nbsp;   background: linear-gradient(135deg, rgba(74,222,128,0.12), rgba(34,211,238,0.08));

&nbsp;   border: 1px solid rgba(74,222,128,0.25);

&nbsp;   border-radius: 16px;

&nbsp;   padding: 14px;

&nbsp;   margin-bottom: 10px;

&nbsp; }

&nbsp; .weekly-row { display: flex; justify-content: space-between; align-items: flex-start; }

&nbsp; .weekly-left .wl-title { font-size: 11px; color: var(--muted); font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }

&nbsp; .weekly-left .wl-amount { font-family: 'Fraunces', serif; font-size: 24px; font-weight: 900; color: var(--accent); margin-top: 2px; }

&nbsp; .weekly-left .wl-sub { font-size: 11px; color: var(--muted); margin-top: 2px; }

&nbsp; .days-remain {

&nbsp;   background: rgba(74,222,128,0.12);

&nbsp;   border-radius: 10px;

&nbsp;   padding: 8px 10px;

&nbsp;   text-align: center;

&nbsp; }

&nbsp; .days-remain .dr-num { font-family: 'Fraunces', serif; font-size: 22px; font-weight: 900; color: var(--accent); }

&nbsp; .days-remain .dr-label { font-size: 9px; color: var(--muted); font-weight: 600; text-transform: uppercase; }

&nbsp; .cats-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-bottom: 10px; }

&nbsp; .cat-box {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 10px;

&nbsp; }

&nbsp; .cat-box .cat-icon { font-size: 18px; }

&nbsp; .cat-box .cat-name { font-size: 10px; color: var(--muted); font-weight: 600; margin-top: 4px; text-transform: uppercase; letter-spacing: 0.5px; }

&nbsp; .cat-box .cat-remaining { font-size: 14px; font-weight: 700; margin-top: 3px; }

&nbsp; .cat-box .cat-total { font-size: 10px; color: var(--muted); }

&nbsp; .alert-banner {

&nbsp;   border-radius: 12px;

&nbsp;   padding: 10px 12px;

&nbsp;   margin-bottom: 10px;

&nbsp;   display: flex;

&nbsp;   align-items: flex-start;

&nbsp;   gap: 8px;

&nbsp;   font-size: 11px;

&nbsp;   line-height: 1.5;

&nbsp; }

&nbsp; .alert-banner.warn { background: rgba(251,191,36,0.12); border: 1px solid rgba(251,191,36,0.3); color: var(--warn); }

&nbsp; .alert-banner.danger { background: rgba(248,113,113,0.12); border: 1px solid rgba(248,113,113,0.3); color: var(--danger); }

&nbsp; .alert-banner.info { background: rgba(34,211,238,0.12); border: 1px solid rgba(34,211,238,0.3); color: var(--accent2); }



&nbsp; /\* ─── PAGE 6: ADD EXPENSE ─── \*/

&nbsp; .amount-display {

&nbsp;   text-align: center;

&nbsp;   padding: 18px 0;

&nbsp; }

&nbsp; .amt-value { font-family: 'Fraunces', serif; font-size: 42px; font-weight: 900; color: var(--text); }

&nbsp; .amt-currency { font-size: 18px; color: var(--muted); font-weight: 400; }

&nbsp; .cat-pills { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }

&nbsp; .cat-pill {

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   gap: 5px;

&nbsp;   padding: 8px 14px;

&nbsp;   border-radius: 24px;

&nbsp;   font-size: 12px;

&nbsp;   font-weight: 600;

&nbsp;   border: 1px solid var(--border);

&nbsp;   color: var(--muted);

&nbsp;   cursor: pointer;

&nbsp;   background: var(--surface2);

&nbsp; }

&nbsp; .cat-pill.sel { border-color: var(--accent); color: var(--accent); background: rgba(74,222,128,0.1); }

&nbsp; .numpad {

&nbsp;   display: grid;

&nbsp;   grid-template-columns: 1fr 1fr 1fr;

&nbsp;   gap: 8px;

&nbsp;   margin-top: 12px;

&nbsp; }

&nbsp; .numpad-key {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 14px;

&nbsp;   text-align: center;

&nbsp;   font-size: 16px;

&nbsp;   font-weight: 700;

&nbsp;   cursor: pointer;

&nbsp; }

&nbsp; .numpad-key.action { background: var(--accent); color: #0d0f14; border-color: var(--accent); }

&nbsp; .numpad-key.del { font-size: 18px; }



&nbsp; /\* ─── PAGE 7: EXPENSE HISTORY ─── \*/

&nbsp; .filter-row { display: flex; gap: 6px; margin-bottom: 12px; overflow-x: auto; padding-bottom: 4px; }

&nbsp; .filter-chip {

&nbsp;   padding: 6px 12px;

&nbsp;   border-radius: 20px;

&nbsp;   font-size: 11px;

&nbsp;   font-weight: 600;

&nbsp;   white-space: nowrap;

&nbsp;   border: 1px solid var(--border);

&nbsp;   color: var(--muted);

&nbsp;   flex-shrink: 0;

&nbsp;   cursor: pointer;

&nbsp; }

&nbsp; .filter-chip.active { background: rgba(74,222,128,0.12); border-color: var(--accent); color: var(--accent); }

&nbsp; .expense-group-label { font-size: 11px; color: var(--muted); font-weight: 700; margin: 12px 0 6px; letter-spacing: 0.5px; text-transform: uppercase; }

&nbsp; .expense-row {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 11px 12px;

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   gap: 10px;

&nbsp;   margin-bottom: 6px;

&nbsp; }

&nbsp; .expense-cat-icon {

&nbsp;   width: 34px;

&nbsp;   height: 34px;

&nbsp;   border-radius: 10px;

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: center;

&nbsp;   font-size: 16px;

&nbsp;   flex-shrink: 0;

&nbsp; }

&nbsp; .exp-info { flex: 1; }

&nbsp; .exp-name { font-size: 13px; font-weight: 600; }

&nbsp; .exp-meta { font-size: 10px; color: var(--muted); margin-top: 2px; }

&nbsp; .exp-amount { font-size: 13px; font-weight: 700; }

&nbsp; .exp-amount.neg { color: var(--danger); }

&nbsp; .week-summary-bar {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   border-radius: 12px;

&nbsp;   padding: 12px;

&nbsp;   margin-bottom: 10px;

&nbsp; }

&nbsp; .ws-row { display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 6px; }

&nbsp; .ws-row .ws-label { color: var(--muted); font-weight: 500; }

&nbsp; .ws-row .ws-val { font-weight: 700; }



&nbsp; /\* ─── PAGE 8: REPORTS / ANALYTICS ─── \*/

&nbsp; .donut-area {

&nbsp;   display: flex;

&nbsp;   flex-direction: column;

&nbsp;   align-items: center;

&nbsp;   padding: 10px 0;

&nbsp; }

&nbsp; .donut-visual {

&nbsp;   width: 110px;

&nbsp;   height: 110px;

&nbsp;   border-radius: 50%;

&nbsp;   background: conic-gradient(

&nbsp;     var(--accent) 0% 35%,

&nbsp;     #f59e0b 35% 55%,

&nbsp;     var(--accent2) 55% 72%,

&nbsp;     #a78bfa 72% 85%,

&nbsp;     var(--border) 85% 100%

&nbsp;   );

&nbsp;   position: relative;

&nbsp;   margin-bottom: 12px;

&nbsp; }

&nbsp; .donut-hole {

&nbsp;   position: absolute;

&nbsp;   top: 50%; left: 50%;

&nbsp;   transform: translate(-50%,-50%);

&nbsp;   width: 64px;

&nbsp;   height: 64px;

&nbsp;   background: var(--surface2);

&nbsp;   border-radius: 50%;

&nbsp;   display: flex;

&nbsp;   flex-direction: column;

&nbsp;   align-items: center;

&nbsp;   justify-content: center;

&nbsp; }

&nbsp; .donut-hole .dh-num { font-family: 'Fraunces', serif; font-size: 14px; font-weight: 900; }

&nbsp; .donut-hole .dh-label { font-size: 8px; color: var(--muted); font-weight: 600; }

&nbsp; .legend-row { display: flex; align-items: center; gap: 6px; margin-bottom: 6px; }

&nbsp; .legend-dot { width: 10px; height: 10px; border-radius: 3px; flex-shrink: 0; }

&nbsp; .legend-name { font-size: 12px; flex: 1; }

&nbsp; .legend-pct { font-size: 12px; font-weight: 700; color: var(--muted); }

&nbsp; .bar-chart { margin-top: 10px; }

&nbsp; .bar-row { margin-bottom: 8px; }

&nbsp; .bar-row-header { display: flex; justify-content: space-between; font-size: 11px; margin-bottom: 3px; }

&nbsp; .bar-row-header .bh-week { color: var(--muted); font-weight: 600; }

&nbsp; .bar-row-header .bh-amt { font-weight: 700; }

&nbsp; .bar-track { height: 8px; background: var(--border); border-radius: 4px; overflow: hidden; }

&nbsp; .bar-fill { height: 100%; border-radius: 4px; }



&nbsp; /\* ─── PAGE 9: EMERGENCY \& SAVINGS ─── \*/

&nbsp; .protect-card {

&nbsp;   border-radius: 16px;

&nbsp;   padding: 16px;

&nbsp;   margin-bottom: 10px;

&nbsp;   position: relative;

&nbsp;   overflow: hidden;

&nbsp; }

&nbsp; .protect-card.emergency { background: linear-gradient(135deg, rgba(251,191,36,0.1), rgba(251,191,36,0.05)); border: 1px solid rgba(251,191,36,0.3); }

&nbsp; .protect-card.savings { background: linear-gradient(135deg, rgba(74,222,128,0.1), rgba(34,211,238,0.05)); border: 1px solid rgba(74,222,128,0.25); }

&nbsp; .protect-card .pc-icon { font-size: 28px; margin-bottom: 8px; }

&nbsp; .protect-card .pc-title { font-size: 11px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.5px; }

&nbsp; .protect-card .pc-amount { font-family: 'Fraunces', serif; font-size: 28px; font-weight: 900; margin-top: 4px; }

&nbsp; .protect-card.emergency .pc-amount { color: var(--warn); }

&nbsp; .protect-card.savings .pc-amount { color: var(--accent); }

&nbsp; .protect-card .pc-sub { font-size: 11px; color: var(--muted); margin-top: 4px; }

&nbsp; .protect-card .pc-lock {

&nbsp;   position: absolute;

&nbsp;   right: 16px;

&nbsp;   top: 16px;

&nbsp;   font-size: 22px;

&nbsp;   opacity: 0.4;

&nbsp; }



&nbsp; /\* ─── PAGE 10: PROFILE / SETTINGS ─── \*/

&nbsp; .profile-avatar {

&nbsp;   width: 56px;

&nbsp;   height: 56px;

&nbsp;   border-radius: 18px;

&nbsp;   background: linear-gradient(135deg, var(--accent), var(--accent2));

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: center;

&nbsp;   font-size: 24px;

&nbsp;   font-weight: 700;

&nbsp;   color: #0d0f14;

&nbsp; }

&nbsp; .profile-info-row { display: flex; align-items: center; gap: 12px; margin-bottom: 18px; }

&nbsp; .profile-name { font-size: 16px; font-weight: 700; }

&nbsp; .profile-email { font-size: 11px; color: var(--muted); margin-top: 2px; }

&nbsp; .settings-group { margin-bottom: 16px; }

&nbsp; .settings-item {

&nbsp;   background: var(--surface2);

&nbsp;   border: 1px solid var(--border);

&nbsp;   display: flex;

&nbsp;   align-items: center;

&nbsp;   justify-content: space-between;

&nbsp;   padding: 12px 14px;

&nbsp;   font-size: 13px;

&nbsp;   font-weight: 500;

&nbsp; }

&nbsp; .settings-item:first-child { border-radius: 12px 12px 0 0; }

&nbsp; .settings-item:last-child { border-radius: 0 0 12px 12px; }

&nbsp; .settings-item:only-child { border-radius: 12px; }

&nbsp; .settings-item:not(:last-child) { border-bottom: 1px solid var(--border); }

&nbsp; .settings-item .si-left { display: flex; align-items: center; gap: 10px; }

&nbsp; .settings-item .si-icon { font-size: 16px; }

&nbsp; .toggle {

&nbsp;   width: 36px;

&nbsp;   height: 20px;

&nbsp;   background: var(--accent);

&nbsp;   border-radius: 10px;

&nbsp;   position: relative;

&nbsp; }

&nbsp; .toggle::after {

&nbsp;   content: '';

&nbsp;   position: absolute;

&nbsp;   right: 3px;

&nbsp;   top: 3px;

&nbsp;   width: 14px;

&nbsp;   height: 14px;

&nbsp;   background: white;

&nbsp;   border-radius: 50%;

&nbsp; }

&nbsp; .toggle.off { background: var(--border); }

&nbsp; .toggle.off::after { right: auto; left: 3px; }

&nbsp; .chevron { color: var(--muted); font-size: 14px; }



&nbsp; /\* ─── DECORATIVE FLOW ARROWS ─── \*/

&nbsp; .flow-arrow {

&nbsp;   text-align: center;

&nbsp;   font-size: 24px;

&nbsp;   color: var(--border);

&nbsp;   padding: 8px 0;

&nbsp; }

</style>

</head>

<body>



<div class="page-header">

&nbsp; <h1>Student Budget Manager</h1>

&nbsp; <p>Mobile App — UI/UX Screen Designs (10 Screens)</p>

</div>



<div class="screens-grid">



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 1: SPLASH / ONBOARDING -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 01</div>

&nbsp;     <h2>Splash / Onboarding</h2>

&nbsp;     <p>First impression, value proposition, and entry point to auth</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons">

&nbsp;           <span>●●●</span>

&nbsp;           <span>WiFi</span>

&nbsp;           <div class="status-dot"></div>

&nbsp;         </div>

&nbsp;       </div>

&nbsp;       <div class="phone-content">

&nbsp;         <div class="splash-bg">

&nbsp;           <div class="splash-logo">💰</div>

&nbsp;           <div class="splash-title">Budget<br>Manager</div>

&nbsp;           <div class="splash-sub">Make your semester money last — automatic weekly limits, smart tracking, real peace of mind.</div>

&nbsp;           <div class="feature-row">

&nbsp;             <div class="feature-chip">

&nbsp;               <span>📊</span>Auto Weekly Limit

&nbsp;             </div>

&nbsp;             <div class="feature-chip">

&nbsp;               <span>⚡</span>5-sec Entry

&nbsp;             </div>

&nbsp;             <div class="feature-chip">

&nbsp;               <span>🛡️</span>Protected Savings

&nbsp;             </div>

&nbsp;           </div>

&nbsp;           <div class="auth-btns">

&nbsp;             <button class="btn-full btn-green">Create Free Account</button>

&nbsp;             <div class="or-line">Already have an account?</div>

&nbsp;             <button class="btn-full btn-outline">Log In</button>

&nbsp;           </div>

&nbsp;         </div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 2: LOGIN / REGISTER -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 02</div>

&nbsp;     <h2>Register / Login</h2>

&nbsp;     <p>Account creation with email \& password. Secure, mobile-optimised form</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:8px;">

&nbsp;         <div class="login-header">

&nbsp;           <h3>Create Account</h3>

&nbsp;           <p>Join thousands of students managing money smarter</p>

&nbsp;         </div>



&nbsp;         <div class="form-group">

&nbsp;           <label>Full Name</label>

&nbsp;           <div class="form-input">Amara Njoku</div>

&nbsp;         </div>

&nbsp;         <div class="form-group">

&nbsp;           <label>University Email</label>

&nbsp;           <div class="form-input focused" style="border-color:var(--accent);">amara@udsm.ac.tz ✓</div>

&nbsp;         </div>

&nbsp;         <div class="form-group">

&nbsp;           <label>Password</label>

&nbsp;           <div class="form-input" style="justify-content:space-between;">

&nbsp;             <span>••••••••</span>

&nbsp;             <span style="color:var(--muted);font-size:16px;">👁</span>

&nbsp;           </div>

&nbsp;         </div>

&nbsp;         <div class="form-group">

&nbsp;           <label>Confirm Password</label>

&nbsp;           <div class="form-input">••••••••</div>

&nbsp;         </div>



&nbsp;         <button class="btn-full btn-green" style="margin-top:6px;">Create Account →</button>



&nbsp;         <div class="or-line" style="margin:12px 0;">— or sign up with —</div>

&nbsp;         <div class="social-row">

&nbsp;           <div class="social-btn">🔵 Google</div>

&nbsp;           <div class="social-btn">📘 Facebook</div>

&nbsp;         </div>



&nbsp;         <div style="text-align:center;font-size:11px;color:var(--muted);margin-top:12px;">

&nbsp;           Already have an account? <span style="color:var(--accent);font-weight:700;">Log In</span>

&nbsp;         </div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 3: BUDGET SETUP WIZARD (Step 1-2) -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 03</div>

&nbsp;     <h2>Budget Setup — Money \& Duration</h2>

&nbsp;     <p>4-step guided wizard. Step 1: Enter total money. Step 2: Choose duration</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:4px;">

&nbsp;         <div class="wizard-progress">

&nbsp;           <div class="wizard-step done"></div>

&nbsp;           <div class="wizard-step active"></div>

&nbsp;           <div class="wizard-step"></div>

&nbsp;           <div class="wizard-step"></div>

&nbsp;         </div>



&nbsp;         <div class="step-label">Step 2 of 4</div>

&nbsp;         <div class="step-title">How long must this<br>money last? 📅</div>



&nbsp;         <div class="input-label">Budget Duration</div>

&nbsp;         <div class="duration-pills">

&nbsp;           <div class="dur-pill">4 weeks</div>

&nbsp;           <div class="dur-pill">6 weeks</div>

&nbsp;           <div class="dur-pill sel">10 weeks</div>

&nbsp;           <div class="dur-pill">1 semester</div>

&nbsp;           <div class="dur-pill">Custom</div>

&nbsp;         </div>



&nbsp;         <div class="card" style="margin-top:4px;">

&nbsp;           <div style="font-size:11px;color:var(--muted);font-weight:600;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:10px;">Your Total Money</div>

&nbsp;           <div style="font-family:'Fraunces',serif;font-size:30px;font-weight:900;color:var(--accent);">600,000 TZS</div>

&nbsp;           <div style="font-size:11px;color:var(--muted);margin-top:4px;">entered in previous step</div>

&nbsp;         </div>



&nbsp;         <div class="card" style="background:rgba(74,222,128,0.06);border-color:rgba(74,222,128,0.25);">

&nbsp;           <div style="font-size:11px;color:var(--muted);font-weight:600;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:8px;">Calculated Preview</div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;margin-bottom:5px;">

&nbsp;             <span style="color:var(--muted);">Emergency (10%)</span>

&nbsp;             <span style="font-weight:700;color:var(--warn);">60,000 TZS</span>

&nbsp;           </div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;margin-bottom:5px;">

&nbsp;             <span style="color:var(--muted);">Savings (5%)</span>

&nbsp;             <span style="font-weight:700;color:var(--accent);">30,000 TZS</span>

&nbsp;           </div>

&nbsp;           <div style="border-top:1px solid var(--border);margin:8px 0;"></div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:13px;">

&nbsp;             <span style="font-weight:700;">Safe Weekly Limit</span>

&nbsp;             <span style="font-family:'Fraunces',serif;font-size:16px;font-weight:900;color:var(--accent);">51,000 TZS</span>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <button class="btn-full btn-green" style="margin-top:8px;">Next: Your Living Costs →</button>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 4: BUDGET SETUP — LIVING COSTS -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 04</div>

&nbsp;     <h2>Budget Setup — Living Costs</h2>

&nbsp;     <p>Step 3: Meal costs, transport, academic expenses \&amp; minimum thresholds</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:4px;">

&nbsp;         <div class="wizard-progress">

&nbsp;           <div class="wizard-step done"></div>

&nbsp;           <div class="wizard-step done"></div>

&nbsp;           <div class="wizard-step active"></div>

&nbsp;           <div class="wizard-step"></div>

&nbsp;         </div>



&nbsp;         <div class="step-label">Step 3 of 4</div>

&nbsp;         <div class="step-title">Estimate your weekly<br>living costs 🍽️</div>



&nbsp;         <div class="section-title">Daily Meals</div>

&nbsp;         <div class="meal-row">

&nbsp;           <div class="meal-box">

&nbsp;             <div class="meal-icon">🌅</div>

&nbsp;             <div class="meal-name">Breakfast</div>

&nbsp;             <div class="meal-val">2,000</div>

&nbsp;           </div>

&nbsp;           <div class="meal-box" style="border-color:var(--accent);">

&nbsp;             <div class="meal-icon">☀️</div>

&nbsp;             <div class="meal-name">Lunch</div>

&nbsp;             <div class="meal-val" style="color:var(--accent2);">4,500</div>

&nbsp;           </div>

&nbsp;           <div class="meal-box">

&nbsp;             <div class="meal-icon">🌙</div>

&nbsp;             <div class="meal-name">Dinner</div>

&nbsp;             <div class="meal-val">3,500</div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="section-title">Transport</div>

&nbsp;         <div class="card">

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;margin-bottom:6px;">

&nbsp;             <span style="color:var(--muted);">Cost per trip</span>

&nbsp;             <span style="font-weight:700;">800 TZS</span>

&nbsp;           </div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;">

&nbsp;             <span style="color:var(--muted);">Campus days / week</span>

&nbsp;             <div style="display:flex;gap:6px;">

&nbsp;               <div class="dur-pill" style="padding:3px 9px;font-size:10px;">3</div>

&nbsp;               <div class="dur-pill sel" style="padding:3px 9px;font-size:10px;">4</div>

&nbsp;               <div class="dur-pill" style="padding:3px 9px;font-size:10px;">5</div>

&nbsp;             </div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="section-title">Academic Weekly</div>

&nbsp;         <div class="input-field">

&nbsp;           <span>Stationery, printing, etc.</span>

&nbsp;           <span style="color:var(--accent);font-weight:700;">7,000</span>

&nbsp;         </div>



&nbsp;         <div style="background:rgba(34,211,238,0.08);border:1px solid rgba(34,211,238,0.2);border-radius:12px;padding:10px;margin-top:6px;">

&nbsp;           <div style="font-size:10px;color:var(--accent2);font-weight:700;margin-bottom:4px;">💡 Set your MINIMUMS too</div>

&nbsp;           <div style="font-size:11px;color:var(--muted);line-height:1.5;">What's the absolute least you can spend on food, transport \&amp; academic? Used if your budget needs adjusting.</div>

&nbsp;           <div style="color:var(--accent2);font-size:11px;font-weight:600;margin-top:6px;cursor:pointer;">+ Set minimums →</div>

&nbsp;         </div>



&nbsp;         <button class="btn-full btn-green" style="margin-top:12px;">Check Feasibility →</button>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 5: FEASIBILITY REPORT -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 05</div>

&nbsp;     <h2>Feasibility Check</h2>

&nbsp;     <p>System checks if budget covers living costs. Shows solutions if not</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:8px;">

&nbsp;         <div class="feasibility-header">

&nbsp;           <div class="big-status-icon">⚠️</div>

&nbsp;           <div class="feasibility-title">Budget Needs Adjusting</div>

&nbsp;           <div class="feasibility-sub">Your estimated weekly costs exceed your<br>safe weekly limit. Let's fix this together.</div>

&nbsp;         </div>



&nbsp;         <div class="compare-grid">

&nbsp;           <div class="compare-box ok">

&nbsp;             <div class="c-label">Your Weekly Limit</div>

&nbsp;             <div class="c-val">51,000</div>

&nbsp;             <div style="font-size:10px;color:var(--muted);margin-top:2px;">TZS</div>

&nbsp;           </div>

&nbsp;           <div class="compare-box bad">

&nbsp;             <div class="c-label">Estimated Costs</div>

&nbsp;             <div class="c-val">60,000</div>

&nbsp;             <div style="font-size:10px;color:var(--muted);margin-top:2px;">TZS</div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="alert-banner danger" style="margin-bottom:12px;">

&nbsp;           <span>❗</span>

&nbsp;           <span>You're 9,000 TZS over budget per week. Try one of these solutions:</span>

&nbsp;         </div>



&nbsp;         <div class="section-title">Recommended Solutions</div>



&nbsp;         <div class="solution-item" style="border-color:rgba(74,222,128,0.3);">

&nbsp;           <div class="sol-num">1</div>

&nbsp;           <div class="sol-text">

&nbsp;             <strong>Reduce Daily Costs</strong>

&nbsp;             Cut food/transport to your set minimums to close the gap

&nbsp;           </div>

&nbsp;           <span style="color:var(--accent);font-size:18px;">›</span>

&nbsp;         </div>



&nbsp;         <div class="solution-item">

&nbsp;           <div class="sol-num">2</div>

&nbsp;           <div class="sol-text">

&nbsp;             <strong>Lower Protection Funds</strong>

&nbsp;             Release some Emergency/Savings (above your floors)

&nbsp;           </div>

&nbsp;           <span style="color:var(--muted);font-size:18px;">›</span>

&nbsp;         </div>



&nbsp;         <div class="solution-item">

&nbsp;           <div class="sol-num">3</div>

&nbsp;           <div class="sol-text">

&nbsp;             <strong>Extend Duration + Future Income</strong>

&nbsp;             Add expected income to bridge the gap

&nbsp;           </div>

&nbsp;           <span style="color:var(--muted);font-size:18px;">›</span>

&nbsp;         </div>



&nbsp;         <div class="solution-item">

&nbsp;           <div class="sol-num" style="background:rgba(248,113,113,0.15);color:var(--danger);">4</div>

&nbsp;           <div class="sol-text">

&nbsp;             <strong>Bare Essentials Mode</strong>

&nbsp;             Last resort — crisis budget projection

&nbsp;           </div>

&nbsp;           <span style="color:var(--muted);font-size:18px;">›</span>

&nbsp;         </div>



&nbsp;         <div style="height:8px;"></div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 6: DASHBOARD (HOME) -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 06</div>

&nbsp;     <h2>Dashboard (Home)</h2>

&nbsp;     <p>Main screen shown on every login. Real-time balance, weekly limit, category breakdown \&amp; alerts</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:2px;">

&nbsp;         <div class="dash-greeting">Good morning, <strong>Amara</strong> 👋</div>



&nbsp;         <div class="big-balance">

&nbsp;           <div class="bal-label">Total Remaining</div>

&nbsp;           <div class="bal-amount">487,200</div>

&nbsp;           <div class="bal-sub">TZS · of 510,000 spendable</div>

&nbsp;           <div style="margin-top:8px;">

&nbsp;             <span class="badge badge-safe">● Safe Track</span>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="weekly-card">

&nbsp;           <div class="weekly-row">

&nbsp;             <div class="weekly-left">

&nbsp;               <div class="wl-title">This Week's Budget</div>

&nbsp;               <div class="wl-amount">32,400</div>

&nbsp;               <div class="wl-sub">of 51,000 TZS remaining</div>

&nbsp;               <div style="margin-top:6px;">

&nbsp;                 <div class="progress-bar-wrap">

&nbsp;                   <div class="progress-fill fill-warn" style="width:36%;"></div>

&nbsp;                 </div>

&nbsp;               </div>

&nbsp;             </div>

&nbsp;             <div class="days-remain">

&nbsp;               <div class="dr-num">4</div>

&nbsp;               <div class="dr-label">days left<br>this week</div>

&nbsp;             </div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="alert-banner warn">

&nbsp;           <span>⚡</span>

&nbsp;           <span>You've spent 63% of your weekly food budget. <strong>Slow down a bit.</strong></span>

&nbsp;         </div>



&nbsp;         <div class="section-title">Category Balances</div>

&nbsp;         <div class="cats-grid">

&nbsp;           <div class="cat-box">

&nbsp;             <div class="cat-icon">🍽️</div>

&nbsp;             <div class="cat-name">Food</div>

&nbsp;             <div class="cat-remaining" style="color:var(--warn);">16,600</div>

&nbsp;             <div class="cat-total">of 45,000 TZS</div>

&nbsp;           </div>

&nbsp;           <div class="cat-box">

&nbsp;             <div class="cat-icon">🚌</div>

&nbsp;             <div class="cat-name">Transport</div>

&nbsp;             <div class="cat-remaining" style="color:var(--accent);">6,400</div>

&nbsp;             <div class="cat-total">of 8,000 TZS</div>

&nbsp;           </div>

&nbsp;           <div class="cat-box">

&nbsp;             <div class="cat-icon">📚</div>

&nbsp;             <div class="cat-name">Academic</div>

&nbsp;             <div class="cat-remaining" style="color:var(--accent);">5,200</div>

&nbsp;             <div class="cat-total">of 7,000 TZS</div>

&nbsp;           </div>

&nbsp;           <div class="cat-box">

&nbsp;             <div class="cat-icon">🎯</div>

&nbsp;             <div class="cat-name">Personal</div>

&nbsp;             <div class="cat-remaining" style="color:var(--accent2);">4,200</div>

&nbsp;             <div class="cat-total">of 7,500 TZS</div>

&nbsp;           </div>

&nbsp;         </div>

&nbsp;       </div>



&nbsp;       <div class="bottom-nav">

&nbsp;         <div class="nav-item active">

&nbsp;           <div class="nav-icon">🏠</div>

&nbsp;           <div class="nav-text" style="color:var(--accent);">Home</div>

&nbsp;         </div>

&nbsp;         <div class="nav-item">

&nbsp;           <div class="nav-icon">➕</div>

&nbsp;           <div class="nav-text">Add</div>

&nbsp;         </div>

&nbsp;         <div class="nav-item">

&nbsp;           <div class="nav-icon">📋</div>

&nbsp;           <div class="nav-text">History</div>

&nbsp;         </div>

&nbsp;         <div class="nav-item">

&nbsp;           <div class="nav-icon">📊</div>

&nbsp;           <div class="nav-text">Reports</div>

&nbsp;         </div>

&nbsp;         <div class="nav-item">

&nbsp;           <div class="nav-icon">👤</div>

&nbsp;           <div class="nav-text">Profile</div>

&nbsp;         </div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 7: ADD EXPENSE -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 07</div>

&nbsp;     <h2>Add Expense</h2>

&nbsp;     <p>Ultra-fast entry. Category quick-select + numpad. Completes in ≤5 sec, ≤3 taps</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:4px;">

&nbsp;         <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;">

&nbsp;           <div style="font-family:'Fraunces',serif;font-size:20px;font-weight:900;">Add Expense</div>

&nbsp;           <div style="font-size:11px;color:var(--muted);">Tue, Mar 3</div>

&nbsp;         </div>



&nbsp;         <div class="amount-display">

&nbsp;           <span class="amt-currency">TZS </span>

&nbsp;           <span class="amt-value">4,500</span>

&nbsp;           <span style="font-size:28px;color:var(--border);">|</span>

&nbsp;         </div>



&nbsp;         <div class="section-title" style="margin-top:0;">Category</div>

&nbsp;         <div class="cat-pills">

&nbsp;           <div class="cat-pill">🍽️ Food</div>

&nbsp;           <div class="cat-pill sel">🚌 Transport</div>

&nbsp;           <div class="cat-pill">📚 Academic</div>

&nbsp;           <div class="cat-pill">🎯 Personal</div>

&nbsp;           <div class="cat-pill">➕ Other</div>

&nbsp;         </div>



&nbsp;         <div style="margin-bottom:8px;">

&nbsp;           <div class="input-label">Note (optional)</div>

&nbsp;           <div class="input-field" style="color:var(--muted);">e.g. Daladala to campus…</div>

&nbsp;         </div>



&nbsp;         <div class="numpad">

&nbsp;           <div class="numpad-key">1</div>

&nbsp;           <div class="numpad-key">2</div>

&nbsp;           <div class="numpad-key">3</div>

&nbsp;           <div class="numpad-key">4</div>

&nbsp;           <div class="numpad-key">5</div>

&nbsp;           <div class="numpad-key">6</div>

&nbsp;           <div class="numpad-key">7</div>

&nbsp;           <div class="numpad-key">8</div>

&nbsp;           <div class="numpad-key">9</div>

&nbsp;           <div class="numpad-key" style="color:var(--muted);">000</div>

&nbsp;           <div class="numpad-key">0</div>

&nbsp;           <div class="numpad-key del" style="color:var(--muted);">⌫</div>

&nbsp;         </div>



&nbsp;         <button class="btn-full btn-green" style="margin-top:10px;border-radius:14px;font-size:14px;">Save Expense ✓</button>

&nbsp;       </div>



&nbsp;       <div class="bottom-nav">

&nbsp;         <div class="nav-item"><div class="nav-icon">🏠</div><div class="nav-text">Home</div></div>

&nbsp;         <div class="nav-item active"><div class="nav-icon">➕</div><div class="nav-text" style="color:var(--accent);">Add</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📋</div><div class="nav-text">History</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📊</div><div class="nav-text">Reports</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">👤</div><div class="nav-text">Profile</div></div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 8: EXPENSE HISTORY -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 08</div>

&nbsp;     <h2>Expense History</h2>

&nbsp;     <p>Chronological log with category filters and weekly summary totals</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:4px;">

&nbsp;         <div style="font-family:'Fraunces',serif;font-size:20px;font-weight:900;margin-bottom:10px;">History</div>



&nbsp;         <div class="filter-row">

&nbsp;           <div class="filter-chip active">All</div>

&nbsp;           <div class="filter-chip">🍽️ Food</div>

&nbsp;           <div class="filter-chip">🚌 Transport</div>

&nbsp;           <div class="filter-chip">📚 Academic</div>

&nbsp;           <div class="filter-chip">🎯 Personal</div>

&nbsp;         </div>



&nbsp;         <div class="week-summary-bar">

&nbsp;           <div class="ws-row">

&nbsp;             <span class="ws-label">Week 3 Total</span>

&nbsp;             <span class="ws-val" style="color:var(--warn);">43,600 TZS</span>

&nbsp;           </div>

&nbsp;           <div class="progress-bar-wrap" style="margin-bottom:4px;">

&nbsp;             <div class="progress-fill fill-warn" style="width:85%;"></div>

&nbsp;           </div>

&nbsp;           <div style="font-size:10px;color:var(--muted);">85% of 51,000 weekly limit</div>

&nbsp;         </div>



&nbsp;         <div class="expense-group-label">Today — Tue 3 Mar</div>



&nbsp;         <div class="expense-row">

&nbsp;           <div class="expense-cat-icon" style="background:rgba(251,191,36,0.15);">🚌</div>

&nbsp;           <div class="exp-info">

&nbsp;             <div class="exp-name">Daladala to campus</div>

&nbsp;             <div class="exp-meta">Transport · 8:22 AM</div>

&nbsp;           </div>

&nbsp;           <div class="exp-amount neg">−800</div>

&nbsp;         </div>

&nbsp;         <div class="expense-row">

&nbsp;           <div class="expense-cat-icon" style="background:rgba(74,222,128,0.12);">🍽️</div>

&nbsp;           <div class="exp-info">

&nbsp;             <div class="exp-name">Lunch at canteen</div>

&nbsp;             <div class="exp-meta">Food · 1:15 PM</div>

&nbsp;           </div>

&nbsp;           <div class="exp-amount neg">−4,500</div>

&nbsp;         </div>



&nbsp;         <div class="expense-group-label">Yesterday — Mon 2 Mar</div>



&nbsp;         <div class="expense-row">

&nbsp;           <div class="expense-cat-icon" style="background:rgba(167,139,250,0.15);">🎯</div>

&nbsp;           <div class="exp-info">

&nbsp;             <div class="exp-name">Personal items</div>

&nbsp;             <div class="exp-meta">Personal · 3:40 PM</div>

&nbsp;           </div>

&nbsp;           <div class="exp-amount neg">−3,200</div>

&nbsp;         </div>

&nbsp;         <div class="expense-row">

&nbsp;           <div class="expense-cat-icon" style="background:rgba(34,211,238,0.12);">📚</div>

&nbsp;           <div class="exp-info">

&nbsp;             <div class="exp-name">Printed assignment</div>

&nbsp;             <div class="exp-meta">Academic · 10:05 AM</div>

&nbsp;           </div>

&nbsp;           <div class="exp-amount neg">−1,200</div>

&nbsp;         </div>

&nbsp;         <div class="expense-row">

&nbsp;           <div class="expense-cat-icon" style="background:rgba(251,191,36,0.15);">🚌</div>

&nbsp;           <div class="exp-info">

&nbsp;             <div class="exp-name">Return bus fare</div>

&nbsp;             <div class="exp-meta">Transport · 5:00 PM</div>

&nbsp;           </div>

&nbsp;           <div class="exp-amount neg">−800</div>

&nbsp;         </div>

&nbsp;       </div>



&nbsp;       <div class="bottom-nav">

&nbsp;         <div class="nav-item"><div class="nav-icon">🏠</div><div class="nav-text">Home</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">➕</div><div class="nav-text">Add</div></div>

&nbsp;         <div class="nav-item active"><div class="nav-icon">📋</div><div class="nav-text" style="color:var(--accent);">History</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📊</div><div class="nav-text">Reports</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">👤</div><div class="nav-text">Profile</div></div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 9: REPORTS \& ANALYTICS -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 09</div>

&nbsp;     <h2>Reports \& Analytics</h2>

&nbsp;     <p>Spending breakdown by category (donut), week-over-week bar chart, and projections</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:4px;">

&nbsp;         <div style="font-family:'Fraunces',serif;font-size:20px;font-weight:900;margin-bottom:10px;">Reports</div>



&nbsp;         <div class="filter-row" style="margin-bottom:10px;">

&nbsp;           <div class="filter-chip active">This Semester</div>

&nbsp;           <div class="filter-chip">This Month</div>

&nbsp;           <div class="filter-chip">This Week</div>

&nbsp;         </div>



&nbsp;         <div class="card" style="padding:14px 16px;">

&nbsp;           <div class="section-title" style="margin-top:0;">Spending by Category</div>

&nbsp;           <div class="donut-area">

&nbsp;             <div class="donut-visual">

&nbsp;               <div class="donut-hole">

&nbsp;                 <div class="dh-num">112,800</div>

&nbsp;                 <div class="dh-label">total spent</div>

&nbsp;               </div>

&nbsp;             </div>

&nbsp;           </div>

&nbsp;           <div style="width:100%;">

&nbsp;             <div class="legend-row">

&nbsp;               <div class="legend-dot" style="background:var(--accent);"></div>

&nbsp;               <div class="legend-name">🍽️ Food</div>

&nbsp;               <div class="legend-pct">35%</div>

&nbsp;               <div style="font-size:11px;font-weight:700;color:var(--text);min-width:60px;text-align:right;">39,480</div>

&nbsp;             </div>

&nbsp;             <div class="legend-row">

&nbsp;               <div class="legend-dot" style="background:#f59e0b;"></div>

&nbsp;               <div class="legend-name">🚌 Transport</div>

&nbsp;               <div class="legend-pct">20%</div>

&nbsp;               <div style="font-size:11px;font-weight:700;color:var(--text);min-width:60px;text-align:right;">22,560</div>

&nbsp;             </div>

&nbsp;             <div class="legend-row">

&nbsp;               <div class="legend-dot" style="background:var(--accent2);"></div>

&nbsp;               <div class="legend-name">📚 Academic</div>

&nbsp;               <div class="legend-pct">17%</div>

&nbsp;               <div style="font-size:11px;font-weight:700;color:var(--text);min-width:60px;text-align:right;">19,176</div>

&nbsp;             </div>

&nbsp;             <div class="legend-row">

&nbsp;               <div class="legend-dot" style="background:#a78bfa;"></div>

&nbsp;               <div class="legend-name">🎯 Personal</div>

&nbsp;               <div class="legend-pct">13%</div>

&nbsp;               <div style="font-size:11px;font-weight:700;color:var(--text);min-width:60px;text-align:right;">14,664</div>

&nbsp;             </div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="card" style="padding:14px 16px;">

&nbsp;           <div class="section-title" style="margin-top:0;">Weekly Spending Trend</div>

&nbsp;           <div class="bar-chart">

&nbsp;             <div class="bar-row">

&nbsp;               <div class="bar-row-header"><span class="bh-week">Week 1</span><span class="bh-amt" style="color:var(--accent);">44,200</span></div>

&nbsp;               <div class="bar-track"><div class="bar-fill fill-safe" style="width:87%;"></div></div>

&nbsp;             </div>

&nbsp;             <div class="bar-row">

&nbsp;               <div class="bar-row-header"><span class="bh-week">Week 2</span><span class="bh-amt" style="color:var(--warn);">50,100</span></div>

&nbsp;               <div class="bar-track"><div class="bar-fill fill-warn" style="width:98%;"></div></div>

&nbsp;             </div>

&nbsp;             <div class="bar-row">

&nbsp;               <div class="bar-row-header"><span class="bh-week">Week 3 (now)</span><span class="bh-amt" style="color:var(--accent2);">18,500</span></div>

&nbsp;               <div class="bar-track"><div class="bar-fill" style="width:36%;background:var(--accent2);"></div></div>

&nbsp;             </div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="alert-banner info">

&nbsp;           <span>📈</span>

&nbsp;           <span>At current rate you'll finish budget in <strong>week 9</strong>. On track with 1 week buffer.</span>

&nbsp;         </div>

&nbsp;       </div>



&nbsp;       <div class="bottom-nav">

&nbsp;         <div class="nav-item"><div class="nav-icon">🏠</div><div class="nav-text">Home</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">➕</div><div class="nav-text">Add</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📋</div><div class="nav-text">History</div></div>

&nbsp;         <div class="nav-item active"><div class="nav-icon">📊</div><div class="nav-text" style="color:var(--accent);">Reports</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">👤</div><div class="nav-text">Profile</div></div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 10: PROTECTED FUNDS -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 10</div>

&nbsp;     <h2>Protected Funds</h2>

&nbsp;     <p>Emergency reserve \&amp; savings displayed separately, locked from daily spending</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:4px;">

&nbsp;         <div style="font-family:'Fraunces',serif;font-size:20px;font-weight:900;margin-bottom:4px;">Protected Funds</div>

&nbsp;         <div style="font-size:11px;color:var(--muted);margin-bottom:14px;">These funds are separated and cannot be spent accidentally.</div>



&nbsp;         <div class="protect-card emergency">

&nbsp;           <div class="pc-lock">🔒</div>

&nbsp;           <div class="pc-icon">🛡️</div>

&nbsp;           <div class="pc-title">Emergency Reserve</div>

&nbsp;           <div class="pc-amount">60,000</div>

&nbsp;           <div class="pc-sub">TZS · 10% of total budget</div>

&nbsp;           <div style="margin-top:8px;">

&nbsp;             <div class="progress-bar-wrap">

&nbsp;               <div class="progress-fill" style="width:100%;background:var(--warn);"></div>

&nbsp;             </div>

&nbsp;             <div style="font-size:10px;color:var(--muted);margin-top:3px;">Floor: 30,000 TZS minimum · never go below this</div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="protect-card savings">

&nbsp;           <div class="pc-lock">🔒</div>

&nbsp;           <div class="pc-icon">💎</div>

&nbsp;           <div class="pc-title">Savings</div>

&nbsp;           <div class="pc-amount">30,000</div>

&nbsp;           <div class="pc-sub">TZS · 5% of total budget</div>

&nbsp;           <div style="margin-top:8px;">

&nbsp;             <div class="progress-bar-wrap">

&nbsp;               <div class="progress-fill fill-safe" style="width:100%;"></div>

&nbsp;             </div>

&nbsp;             <div style="font-size:10px;color:var(--muted);margin-top:3px;">Floor: 15,000 TZS minimum · your future stability</div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="card" style="margin-top:4px;">

&nbsp;           <div style="font-size:12px;font-weight:700;margin-bottom:8px;">Protection Summary</div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;margin-bottom:5px;">

&nbsp;             <span style="color:var(--muted);">Total Protected</span>

&nbsp;             <span style="font-weight:700;">90,000 TZS</span>

&nbsp;           </div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;margin-bottom:5px;">

&nbsp;             <span style="color:var(--muted);">Total Spendable</span>

&nbsp;             <span style="font-weight:700;color:var(--accent);">487,200 TZS</span>

&nbsp;           </div>

&nbsp;           <div style="display:flex;justify-content:space-between;font-size:12px;">

&nbsp;             <span style="color:var(--muted);">Protection Floor</span>

&nbsp;             <span style="font-weight:700;color:var(--warn);">45,000 TZS</span>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="alert-banner info" style="margin-top:6px;">

&nbsp;           <span>ℹ️</span>

&nbsp;           <span>Protection funds can only be adjusted manually from <strong>Budget Settings</strong>. They will never be spent automatically.</span>

&nbsp;         </div>

&nbsp;       </div>



&nbsp;       <div class="bottom-nav">

&nbsp;         <div class="nav-item"><div class="nav-icon">🏠</div><div class="nav-text">Home</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">➕</div><div class="nav-text">Add</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📋</div><div class="nav-text">History</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📊</div><div class="nav-text">Reports</div></div>

&nbsp;         <div class="nav-item active"><div class="nav-icon">👤</div><div class="nav-text" style="color:var(--accent);">Profile</div></div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <!-- SCREEN 11: PROFILE \& SETTINGS -->

&nbsp; <!-- ═══════════════════════════════════════════════════ -->

&nbsp; <div class="screen-card">

&nbsp;   <div class="screen-label">

&nbsp;     <div class="num">Screen 11</div>

&nbsp;     <h2>Profile \& Settings</h2>

&nbsp;     <p>User account info, notification toggles, security, and budget management</p>

&nbsp;   </div>

&nbsp;   <div class="phone">

&nbsp;     <div class="phone-inner">

&nbsp;       <div class="status-bar">

&nbsp;         <span>9:41</span>

&nbsp;         <div class="status-icons"><div class="status-dot"></div></div>

&nbsp;       </div>

&nbsp;       <div class="phone-content" style="padding-top:8px;">

&nbsp;         <div class="profile-info-row">

&nbsp;           <div class="profile-avatar">AN</div>

&nbsp;           <div>

&nbsp;             <div class="profile-name">Amara Njoku</div>

&nbsp;             <div class="profile-email">amara@udsm.ac.tz</div>

&nbsp;             <div style="margin-top:4px;"><span class="badge badge-info">Active Budget</span></div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="settings-group">

&nbsp;           <div class="section-title" style="margin-top:0;">Notifications</div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">🔔</span> Weekly Alerts</div>

&nbsp;             <div class="toggle"></div>

&nbsp;           </div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">⚡</span> Overspend Warnings</div>

&nbsp;             <div class="toggle"></div>

&nbsp;           </div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">📧</span> Email Notifications</div>

&nbsp;             <div class="toggle off"></div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="settings-group">

&nbsp;           <div class="section-title">Budget</div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">⚙️</span> Edit Budget Setup</div>

&nbsp;             <div class="chevron">›</div>

&nbsp;           </div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">🛡️</span> Protection Floors</div>

&nbsp;             <div class="chevron">›</div>

&nbsp;           </div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">💵</span> Add Future Income</div>

&nbsp;             <div class="chevron">›</div>

&nbsp;           </div>

&nbsp;         </div>



&nbsp;         <div class="settings-group">

&nbsp;           <div class="section-title">Account</div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">🔑</span> Change Password</div>

&nbsp;             <div class="chevron">›</div>

&nbsp;           </div>

&nbsp;           <div class="settings-item">

&nbsp;             <div class="si-left"><span class="si-icon">📤</span> Export Data</div>

&nbsp;             <div class="chevron">›</div>

&nbsp;           </div>

&nbsp;           <div class="settings-item" style="color:var(--danger);">

&nbsp;             <div class="si-left"><span class="si-icon">🚪</span> Log Out</div>

&nbsp;             <div class="chevron" style="color:var(--danger);">›</div>

&nbsp;           </div>

&nbsp;         </div>

&nbsp;       </div>



&nbsp;       <div class="bottom-nav">

&nbsp;         <div class="nav-item"><div class="nav-icon">🏠</div><div class="nav-text">Home</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">➕</div><div class="nav-text">Add</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📋</div><div class="nav-text">History</div></div>

&nbsp;         <div class="nav-item"><div class="nav-icon">📊</div><div class="nav-text">Reports</div></div>

&nbsp;         <div class="nav-item active"><div class="nav-icon">👤</div><div class="nav-text" style="color:var(--accent);">Profile</div></div>

&nbsp;       </div>

&nbsp;     </div>

&nbsp;   </div>

&nbsp; </div>



</div>



<!-- FLOW DIAGRAM FOOTER -->

<div style="max-width:900px;margin:0 auto 60px;padding:0 40px;">

&nbsp; <div style="background:var(--surface2);border:1px solid var(--border);border-radius:20px;padding:28px 32px;">

&nbsp;   <div style="font-family:'Fraunces',serif;font-size:20px;font-weight:900;margin-bottom:16px;">📱 App Navigation Flow</div>

&nbsp;   <div style="display:flex;flex-wrap:wrap;align-items:center;gap:8px;font-size:12px;font-weight:600;">

&nbsp;     <div style="background:rgba(74,222,128,0.12);border:1px solid rgba(74,222,128,0.3);border-radius:8px;padding:6px 12px;color:var(--accent);">01 Splash</div>

&nbsp;     <span style="color:var(--muted);">→</span>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">02 Register/Login</div>

&nbsp;     <span style="color:var(--muted);">→</span>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">03–04 Budget Setup</div>

&nbsp;     <span style="color:var(--muted);">→</span>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">05 Feasibility</div>

&nbsp;     <span style="color:var(--muted);">→</span>

&nbsp;     <div style="background:rgba(74,222,128,0.12);border:1px solid rgba(74,222,128,0.3);border-radius:8px;padding:6px 12px;color:var(--accent);">06 Dashboard ★</div>

&nbsp;   </div>

&nbsp;   <div style="margin-top:12px;display:flex;flex-wrap:wrap;gap:8px;font-size:12px;font-weight:600;">

&nbsp;     <span style="color:var(--muted);font-weight:400;align-self:center;">From dashboard:</span>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">07 Add Expense</div>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">08 History</div>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">09 Reports</div>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">10 Protected Funds</div>

&nbsp;     <div style="background:var(--surface);border:1px solid var(--border);border-radius:8px;padding:6px 12px;">11 Profile/Settings</div>

&nbsp;   </div>

&nbsp; </div>

</div>



</body>

</html>

