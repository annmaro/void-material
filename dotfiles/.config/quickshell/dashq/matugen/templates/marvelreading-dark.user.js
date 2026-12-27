// ==UserScript==
// @name         MarvelReading Grey/Black Theme
// @namespace    void-material
// @match        *://marvelreading.com/*
// @match        *://*.marvelreading.com/*
// @run-at       document-start
// ==/UserScript==

(function () {
    'use strict';

    // Skip Cloudflare Turnstile / challenge pages
    if (
        window.location.hostname.includes('cloudflare.com') ||
        /just a moment/i.test(document.title) ||
        /security check/i.test(document.title) ||
        document.querySelector('#challenge-running, #challenge-form, iframe[src*="challenges.cloudflare.com"]')
    ) {
        return;
    }

    const css = `
:root {
    color-scheme: dark !important;
}

/* Remove blue crosshatch background and set neutral near-black canvas */
html,
body {
    background-color: #0f0f0f !important;
    background-image: none !important;
    color: #dcdcdc !important;
    border-color: #303030 !important;
}

/* Neutral grey/black panels, sidebars, cards, and wrappers */
main,
article,
section,
aside,
header,
footer,
nav,
fieldset,
[class*="container"],
[class*="wrapper"],
[class*="content"],
[class*="panel"],
[class*="card"],
[class*="box"],
[class*="widget"],
[class*="sidebar"],
[class*="modal"],
[class*="dropdown"],
[class*="menu"],
[class*="bg-white"],
[class*="bg-light"],
[class*="bg-blue"],
[class*="bg-primary"],
[class*="bg-info"],
[class*="bg-secondary"] {
    background-color: #181818 !important;
    border-color: #303030 !important;
    color: #dcdcdc !important;
}

/* Strip blue/light header bar backgrounds & watermarks */
header,
[class*="header"],
[class*="heading"],
[class*="title-bar"],
[class*="legend"],
[class*="toolbar"],
[class*="navbar"],
[class*="nav-"],
[class*="subnav"],
[class*="banner-bar"],
[class*="blue"],
[class*="info-bar"] {
    background-color: #222222 !important;
    background-image: none !important;
    color: #e5e5e5 !important;
    border-color: #383838 !important;
}

/* Headings and text — replace faded light grey and blue text */
h1, h2, h3, h4, h5, h6,
legend,
label,
strong,
b {
    color: #e8e8e8 !important;
}

p, li, dt, dd, small, figcaption, caption {
    color: #c8c8c8 !important;
}

/* Links — neutral silver/grey instead of blue */
a,
a:link {
    color: #d4d4d4 !important;
}

a:visited {
    color: #a0a0a0 !important;
}

a:hover,
a:focus-visible {
    color: #ffffff !important;
}

/* Reading order table — keep column 1 (#) red/green status badges intact */
table {
    background-color: #181818 !important;
    border-color: #333333 !important;
    color: #dcdcdc !important;
}

thead,
thead tr,
thead th,
th {
    background-color: #141414 !important;
    color: #e5e5e5 !important;
    border-color: #333333 !important;
}

tbody tr {
    background-color: #181818 !important;
}

tbody tr:nth-child(even) {
    background-color: #1f1f1f !important;
}

tbody tr:hover td:not(:first-child) {
    background-color: #292929 !important;
}

/* Color all non-badge cells dark grey/black with crisp light-grey text */
td:not(:first-child) {
    background-color: inherit !important;
    color: #c8c8c8 !important;
    border-color: #2e2e2e !important;
}

td:not(:first-child) * {
    color: inherit !important;
}

td:not(:first-child) a {
    color: #dcdcdc !important;
}

td:not(:first-child) a:hover {
    color: #ffffff !important;
}

/* White/blue pagination buttons & active page indicator */
[class*="paginat"] a,
[class*="paginat"] button,
[class*="paginat"] span,
[class*="paginat"] li,
[class*="page-item"] a,
[class*="page-link"] {
    background-color: #242424 !important;
    color: #d4d4d4 !important;
    border-color: #3a3a3a !important;
}

[class*="paginat"] .active,
[class*="paginat"] .current,
[class*="paginat"] [aria-current="page"],
[class*="page-item"].active a,
[class*="page-item"].active span,
[class*="page-link"].active {
    background-color: #3d3d3d !important;
    color: #ffffff !important;
    border-color: #555555 !important;
}

[class*="paginat"] a:hover,
[class*="page-link"]:hover {
    background-color: #333333 !important;
    color: #ffffff !important;
}

/* Inputs, selects, buttons */
input,
textarea,
select,
button {
    background-color: #222222 !important;
    color: #e5e5e5 !important;
    border-color: #3a3a3a !important;
}

input::placeholder,
textarea::placeholder {
    color: #8a8a8a !important;
}

input:focus,
textarea:focus,
select:focus,
button:focus-visible {
    border-color: #666666 !important;
    outline-color: #666666 !important;
}

/* Strip white boxes around social badges/buttons like Discord without hiding icons */
a[href*="discord"],
a[href*="facebook"],
a[href*="twitter"],
a[href*="x.com"],
a[href*="threads"],
a[href*="mastodon"],
a[href*="twitch"],
a[href*="youtube"] {
    background-color: #222222 !important;
    border-color: #3a3a3a !important;
    color: #dcdcdc !important;
}

/* Keep comic covers, banners, and avatars completely untouched */
img,
video,
canvas,
picture {
    filter: none !important;
    background-color: transparent !important;
}

/* Subtle dark borders & selection */
hr {
    border-color: #333333 !important;
    background-color: #333333 !important;
}

::selection {
    background-color: #404040 !important;
    color: #ffffff !important;
}

/* Scrollbars */
::-webkit-scrollbar {
    width: 10px;
    height: 10px;
}

::-webkit-scrollbar-track {
    background: #121212 !important;
}

::-webkit-scrollbar-thumb {
    background: #3a3a3a !important;
    border-radius: 5px;
}

::-webkit-scrollbar-thumb:hover {
    background: #525252 !important;
}
`;

    function inject() {
        const target = document.head || document.documentElement;
        if (!target || document.getElementById('marvelreading-grey-black-theme')) return;
        const style = document.createElement('style');
        style.id = 'marvelreading-grey-black-theme';
        style.textContent = css;
        target.appendChild(style);
    }

    inject();
    if (!document.head) {
        document.addEventListener('DOMContentLoaded', inject, { once: true });
    }
})();
