// Interactive 565-municipality map, rank-flip dumbbell, scatter plot & correlation bars
// for /notes/housing-wealth on brussels.wtf (FR / NL / EN).

const I18N = {
  en: {
    reg: { F: "Flanders", W: "Wallonia", B: "Brussels" },
    bruInset: "Brussels-Capital (19)",
    tt: {
      price: "Median House Price",
      pti: "BelCharts Price/Income",
      pwi: "Price ÷ Wealth Index",
      wi: "Composite Wealth Idx",
      opt: "Tax-Opt Cos / 1k",
      corp: "Incorporation Rate",
      apb: "Municipal Tax (APB)",
      bud: "Commune Budget / cap",
      rew: "Est. RE Wealth / cap",
      frApt: "Foreign / Apartments",
      medNote: " (med=100)",
    },
    layers: {
      pwi: {
        desc: "<strong>House Price ÷ Composite Wealth Index</strong> (1.00× = Belgian median). Tax-optimized wealth enclaves (Knokke 0.79×, Latem 0.71×, Lasne 0.58×, Uccle 0.78×) flip cool/teal — only inner Brussels (Schaerbeek 1.62×, Forest 1.59×, Saint-Gilles 1.54×) stays stretched.",
        minLbl: "0.6× (wealth-backed)",
        maxLbl: "1.6× (stretched)",
      },
      pti: {
        desc: "<strong>BelCharts Original: Median House Price ÷ Median Taxable Income</strong> (2024). Merges two opposite worlds in red: inner Brussels (Ixelles 30.6×, Saint-Gilles 24.5×) and domestic wealth enclaves (Knokke 25.3×, Latem 19.4×, Lasne 18.7×).",
        minLbl: "4.5×",
        maxLbl: "22×+",
      },
      opt: {
        desc: "<strong>Tax-Optimization Companies per 1,000 Residents</strong> (Management 7010/7022 + Holdings 6420 + Patrimonium/RE 6810–6820, Statbel VAT 2024). Belgian median = 7.4/1k. Peaks in Sint-Martens-Latem (68.0), Schilde (42.7), Lasne (42.6), Knokke-Heist (30.6).",
        minLbl: "2/1k",
        maxLbl: "28+/1k",
      },
      apb: {
        desc: "<strong>Municipal Income Tax Surtax (APB %, 2026)</strong>. Strong negative correlation with house prices (r = −0.61): Belgium’s priciest enclaves charge the lowest rates (Knokke 0.0%, Schilde 5.0%, Latem 5.5%, Uccle 5.6%, Lasne 5.8%) while poorer Wallonia charges 8.0–8.8%.",
        minLbl: "0–5% (low)",
        maxLbl: "8.8% (high)",
      },
      bud: {
        desc: "<strong>Commune Core Fiscal Budget per Inhabitant (€/cap)</strong> = actual 2024 APB + estimated municipal property tax revenue. Despite lower rates, wealthy enclaves collect the fattest budgets (Knokke €1,945/cap, Brussels €1,771, Coast €1,390–1,583, Uccle €1,361).",
        minLbl: "€550",
        maxLbl: "€1,450+",
      },
    },
    yTitle: "Median House Price (€)",
    xLabels: {
      wi: "Composite Municipal Wealth Index (Belgium median = 100)",
      opt: "Management + Holding + Patrimonium Companies per 1,000 Residents (2024)",
      apb: "Municipal Personal Income Tax Surtax — APB Rate (%, 2026)",
      bud: "Commune Own Core Tax Revenue (APB + Property Tax, €/capita)",
      inc: "Median Net Taxable Income per Tax Return (€, BelCharts denominator)",
    },
    corrs: [
      "Composite Wealth Index (non-circular)",
      "Mgmt Consultancy Cos (NACE 70) / 1k",
      "Tax-Opt Cos (Mgmt + Hold + RE) / 1k",
      "Residential Cadastral Income (KI) / cap",
      "Mean ÷ Median Taxable Income Skew",
      "Corporate Incorporation Rate (% VAT)",
      "Declared 2nd-Home / Rental Net Income",
      "Separately Taxed Income Share (%)",
      "Commune Core Tax Budget (€/cap)",
      "BelCharts: Median Taxable Income",
      "Admin. Disposable Income (ADI)",
      "Municipal Income Tax Rate (APB %)",
    ],
  },
  fr: {
    reg: { F: "Flandre", W: "Wallonie", B: "Bruxelles" },
    bruInset: "Bruxelles-Capitale (19)",
    tt: {
      price: "Prix médian maison",
      pti: "BelCharts Prix/Revenu",
      pwi: "Prix ÷ Indice patrimoine",
      wi: "Indice patrimoine",
      opt: "Sociétés d’opt. / 1k",
      corp: "Taux de mise en société",
      apb: "Taxe communale (IPP)",
      bud: "Budget fiscal / hab.",
      rew: "Patrim. immo / hab.",
      frApt: "Étrangers / Appart.",
      medNote: " (méd=100)",
    },
    layers: {
      pwi: {
        desc: "<strong>Prix des maisons ÷ Indice de patrimoine</strong> (1,00× = médiane belge). Les enclaves d’optimisation (Knokke 0,79×, Laethem 0,71×, Lasne 0,58×, Uccle 0,78×) passent au vert — seule la première couronne bruxelloise (Schaerbeek 1,62×, Forest 1,59×, Saint-Gilles 1,54×) reste tendue.",
        minLbl: "0,6× (aisé)",
        maxLbl: "1,6× (tendu)",
      },
      pti: {
        desc: "<strong>Carte BelCharts : Prix médian ÷ Revenu imposable médian</strong> (2024). Confond en rouge deux réalités opposées : cœur de Bruxelles (Ixelles 30,6×, Saint-Gilles 24,5×) et enclaves patrimoniales (Knokke 25,3×, Laethem 19,4×, Lasne 18,7×).",
        minLbl: "4,5×",
        maxLbl: "22×+",
      },
      opt: {
        desc: "<strong>Sociétés d’optimisation pour 1 000 habitants</strong> (Management 7010/7022 + Holdings 6420 + Sociétés immobilières 6810–6820, Statbel TVA 2024). Médiane belge = 7,4/1k. Pics à Laethem-Saint-Martin (68,0), Schilde (42,7), Lasne (42,6), Knokke-Heist (30,6).",
        minLbl: "2/1k",
        maxLbl: "28+/1k",
      },
      apb: {
        desc: "<strong>Additionnels communaux à l’IPP (%, 2026)</strong>. Forte corrélation négative avec les prix (r = −0,61) : les communes les plus chères taxent le moins (Knokke 0,0 %, Schilde 5,0 %, Laethem 5,5 %, Uccle 5,6 %, Lasne 5,8 %) contre 8,0–8,8 % en Wallonie.",
        minLbl: "0–5 % (bas)",
        maxLbl: "8,8 % (haut)",
      },
      bud: {
        desc: "<strong>Budget fiscal propre par habitant (€/hab.)</strong> = IPP communal 2024 + précompte immobilier estimé. Malgré des taux bas, les communes aisées disposent des budgets les plus élevés (Knokke 1 945 €, Bruxelles 1 771 €, Côte 1 390–1 583 €, Uccle 1 361 €).",
        minLbl: "550 €",
        maxLbl: "1 450 €+",
      },
    },
    yTitle: "Prix médian d’une maison (€)",
    xLabels: {
      wi: "Indice composite de patrimoine communal (médiane belge = 100)",
      opt: "Sociétés de management + holdings + immobilières / 1 000 hab. (2024)",
      apb: "Taxe communale additionnelle à l’IPP (%, 2026)",
      bud: "Recettes fiscales propres de la commune (IPP + PRI, €/hab.)",
      inc: "Revenu net imposable médian par déclaration (€, BelCharts)",
    },
    corrs: [
      "Indice composite de patrimoine (non circulaire)",
      "Sociétés de conseil en gestion (NACE 70) / 1k",
      "Sociétés d’opt. (Mgmt + Hold + Immo) / 1k",
      "Revenu cadastral résidentiel (RC) / hab.",
      "Asymétrie revenu moyen ÷ médian",
      "Taux de mise en société (% TVA)",
      "Revenus immobiliers déclarés (2e résidence/loc.)",
      "Part des revenus taxés distinctement (%)",
      "Budget fiscal communal propre (€/hab.)",
      "BelCharts : Revenu net imposable médian",
      "Revenu disponible administratif (ADI)",
      "Taux communal IPP (APB %)",
    ],
  },
  nl: {
    reg: { F: "Vlaanderen", W: "Wallonië", B: "Brussel" },
    bruInset: "Brussel-Hoofdstad (19)",
    tt: {
      price: "Mediane huizenprijs",
      pti: "BelCharts Prijs/Inkomen",
      pwi: "Prijs ÷ Vermogensindex",
      wi: "Vermogensindex",
      opt: "Opt.-venn. / 1.000 inw.",
      corp: "Vennootschapsgraad",
      apb: "Gemeentebelasting (APB)",
      bud: "Gemeentebudget / inw.",
      rew: "Woningvermogen / inw.",
      frApt: "Buitenlanders / Appart.",
      medNote: " (med=100)",
    },
    layers: {
      pwi: {
        desc: "<strong>Huizenprijs ÷ Vermogensindex</strong> (1,00× = Belgische mediaan). Vermogensenclaves (Knokke 0,79×, Latem 0,71×, Lasne 0,58×, Ukkel 0,78×) kleuren koelgroen — enkel de Brusselse binnenring (Schaarbeek 1,62×, Vorst 1,59×, Sint-Gillis 1,54×) blijft gespannen.",
        minLbl: "0,6× (gedekt)",
        maxLbl: "1,6× (gespannen)",
      },
      pti: {
        desc: "<strong>BelCharts-origineel: Mediane huizenprijs ÷ Mediaan belastbaar inkomen</strong> (2024). Kleurt twee tegenovergestelde werelden rood: binnenstad Brussel (Elsene 30,6×, Sint-Gillis 24,5×) én vermogensenclaves (Knokke 25,3×, Latem 19,4×, Lasne 18,7×).",
        minLbl: "4,5×",
        maxLbl: "22×+",
      },
      opt: {
        desc: "<strong>Optimalisatievennootschappen per 1.000 inwoners</strong> (Management 7010/7022 + Holdings 6420 + Patrimonium/Vastgoed 6810–6820, Statbel btw 2024). Belgische mediaan = 7,4/1k. Top in Sint-Martens-Latem (68,0), Schilde (42,7), Lasne (42,6), Knokke-Heist (30,6).",
        minLbl: "2/1k",
        maxLbl: "28+/1k",
      },
      apb: {
        desc: "<strong>Aanvullende personenbelasting (APB %, 2026)</strong>. Sterke negatieve correlatie met huizenprijzen (r = −0,61): de duurste enclaves heffen het minst (Knokke 0,0%, Schilde 5,0%, Latem 5,5%, Ukkel 5,6%, Lasne 5,8%), tegenover 8,0–8,8% in Wallonië.",
        minLbl: "0–5% (laag)",
        maxLbl: "8,8% (hoog)",
      },
      bud: {
        desc: "<strong>Eigen gemeentelijk belastingbudget per inwoner (€/inw.)</strong> = reële APB 2024 + geschatte gemeentelijke onroerende voorheffing. Ondanks lagere tarieven innen rijke gemeenten het meest (Knokke € 1.945, Brussel € 1.771, Kust € 1.390–1.583, Ukkel € 1.361).",
        minLbl: "€ 550",
        maxLbl: "€ 1.450+",
      },
    },
    yTitle: "Mediane huizenprijs (€)",
    xLabels: {
      wi: "Samengestelde gemeentelijke vermogensindex (Belgische mediaan = 100)",
      opt: "Management- + holding- + vastgoedvennootschappen / 1.000 inw. (2024)",
      apb: "Aanvullende gemeentebelasting op de personenbelasting (APB %, 2026)",
      bud: "Eigen fiscale ontvangsten gemeente (APB + OOV, €/inw.)",
      inc: "Mediaan netto belastbaar inkomen per aangifte (€, BelCharts)",
    },
    corrs: [
      "Samengestelde vermogensindex (niet-circulair)",
      "Managementadviesbureaus (NACE 70) / 1k",
      "Optimalisatievenn. (Mgmt + Hold + Vastgoed) / 1k",
      "Residentieel kadastraal inkomen (KI) / inw.",
      "Scheefheid gemiddeld ÷ mediaan inkomen",
      "Vennootschapsgraad (% btw-plichtigen)",
      "Aangegeven inkomen 2e verblijf / verhuur",
      "Aandeel afzonderlijk belast inkomen (%)",
      "Eigen gemeentelijk belastingbudget (€/inw.)",
      "BelCharts: Mediaan belastbaar inkomen",
      "Administratief beschikbaar inkomen (ADI)",
      "Gemeentebelastingtarief (APB %)",
    ],
  },
};

const LAYER_META = {
  pwi: {
    key: "pwi",
    min: 0.6,
    max: 1.55,
    stops: [[0, [15, 118, 110]], [0.35, [94, 234, 212]], [0.55, [242, 236, 212]], [0.78, [245, 158, 11]], [1, [220, 38, 38]]],
  },
  pti: {
    key: "pti",
    min: 4.5,
    max: 22.0,
    stops: [[0, [30, 64, 175]], [0.3, [96, 165, 250]], [0.5, [242, 236, 212]], [0.75, [249, 115, 22]], [1, [185, 28, 28]]],
  },
  opt: {
    key: "opt",
    min: 2,
    max: 28,
    stops: [[0, [30, 41, 59]], [0.25, [59, 130, 246]], [0.55, [168, 85, 247]], [0.8, [244, 63, 94]], [1, [250, 204, 21]]],
  },
  apb: {
    key: "apb",
    min: 4.8,
    max: 8.8,
    stops: [[0, [16, 185, 129]], [0.35, [110, 231, 183]], [0.6, [253, 230, 138]], [0.82, [249, 115, 22]], [1, [185, 28, 28]]],
  },
  bud: {
    key: "bud",
    min: 550,
    max: 1450,
    stops: [[0, [51, 65, 85]], [0.3, [14, 165, 233]], [0.6, [16, 185, 129]], [0.85, [234, 179, 8]], [1, [249, 115, 22]]],
  },
};

const XMODES = {
  wi: { key: "wi", min: 40, max: 410, fmt: (v) => String(Math.round(v)), ticks: [50, 100, 150, 200, 250, 300, 350, 400] },
  opt: { key: "opt", min: 0, max: 72, fmt: (v) => v.toFixed(0), ticks: [0, 10, 20, 30, 40, 50, 60, 70] },
  apb: { key: "apb", min: -0.3, max: 9.1, fmt: (v) => v.toFixed(0) + "%", ticks: [0, 2, 4, 5, 6, 7, 8, 9] },
  bud: { key: "bud", min: 350, max: 2050, fmt: (v) => "€" + v, ticks: [400, 700, 1000, 1300, 1600, 1900] },
  inc: { key: "inc", min: 20000, max: 47000, fmt: (v) => "€" + (v / 1000).toFixed(0) + "k", ticks: [20000, 25000, 30000, 35000, 40000, 45000] },
};

const CORR_VALS = [
  { r: +0.821, col: "#0f766e" },
  { r: +0.750, col: "#2563eb" },
  { r: +0.741, col: "#2563eb" },
  { r: +0.739, col: "#0f766e" },
  { r: +0.732, col: "#7c3aed" },
  { r: +0.724, col: "#2563eb" },
  { r: +0.711, col: "#7c3aed" },
  { r: +0.701, col: "#7c3aed" },
  { r: +0.655, col: "#d97706" },
  { r: +0.460, col: "#78716c", dim: true },
  { r: +0.450, col: "#78716c", dim: true },
  { r: -0.605, col: "#dc2626" },
];

const REG_COL = { F: "#2563eb", W: "#d97706", B: "#dc2626" };
const LABEL_NIS = new Set(["31043", "21009", "44064", "25119", "11039", "21016", "21007", "81003", "56029", "21015"]);
const SVG_NS = "http://www.w3.org/2000/svg";

function svgEl(tag, attrs, parent) {
  const e = document.createElementNS(SVG_NS, tag);
  for (const [k, v] of Object.entries(attrs || {})) e.setAttribute(k, v);
  if (parent) parent.appendChild(e);
  return e;
}

function localizedName(r, locale) {
  if (locale === "nl") return r.nn || r.nf;
  if (locale === "en") return r.ne || (r.rg === "F" ? r.nn || r.nf : r.nf);
  return r.nf;
}

function interpColor(t, stops) {
  t = Math.max(0, Math.min(1, t));
  for (let i = 0; i < stops.length - 1; i++) {
    const [t0, c0] = stops[i];
    const [t1, c1] = stops[i + 1];
    if (t >= t0 && t <= t1) {
      const u = (t - t0) / (t1 - t0);
      const r = Math.round(c0[0] + (c1[0] - c0[0]) * u);
      const g = Math.round(c0[1] + (c1[1] - c0[1]) * u);
      const b = Math.round(c0[2] + (c1[2] - c0[2]) * u);
      return `rgb(${r},${g},${b})`;
    }
  }
  const c = stops[stops.length - 1][1];
  return `rgb(${c[0]},${c[1]},${c[2]})`;
}

function pearson(pts) {
  const n = pts.length;
  const mx = pts.reduce((s, p) => s + p[0], 0) / n;
  const my = pts.reduce((s, p) => s + p[1], 0) / n;
  let num = 0, dx = 0, dy = 0;
  for (const [x, y] of pts) {
    num += (x - mx) * (y - my);
    dx += (x - mx) ** 2;
    dy += (y - my) ** 2;
  }
  const r = num / Math.sqrt(dx * dy);
  const slope = num / dx;
  return { r, r2: r * r, slope, intercept: my - slope * mx };
}

function initApp(root) {
  const src = root.dataset.src;
  const locale = I18N[root.dataset.locale] ? root.dataset.locale : "en";
  const t = I18N[locale];
  const numLocale = locale === "en" ? "en-GB" : locale === "nl" ? "nl-BE" : "fr-BE";

  const fmtInt = (v) => (v == null ? "—" : Math.round(v).toLocaleString(numLocale));
  const fmtDec = (v, d = 1) => (v == null ? "—" : v.toLocaleString(numLocale, { minimumFractionDigits: d, maximumFractionDigits: d }));

  // Render static correlation bars immediately
  const corrList = root.querySelector("[data-corr-list]");
  if (corrList) {
    const ZERO = 42;
    const SCALE = 56;
    CORR_VALS.forEach((c, idx) => {
      const w = Math.abs(c.r) * SCALE;
      const left = c.r >= 0 ? ZERO : ZERO - w;
      const row = document.createElement("div");
      row.className = "hw-corr-row";
      row.innerHTML = `
        <div class="hw-corr-lbl ${c.dim ? "muted" : ""}">${t.corrs[idx]}</div>
        <div class="hw-corr-track">
          <div class="hw-corr-zero"></div>
          <div class="hw-corr-fill" style="left:${left}%;width:${w}%;background:${c.col}"></div>
        </div>
        <div class="hw-corr-val" style="color:${c.dim ? "inherit" : c.col}">${c.r >= 0 ? "+" : "−"}${Math.abs(c.r).toFixed(2)}</div>
      `;
      corrList.appendChild(row);
    });
  }

  fetch(src)
    .then((res) => res.json())
    .then((data) => {
      mountMap(root, data, locale, t, fmtInt, fmtDec);
      mountRankFlip(root, data.records, locale, fmtDec);
      mountScatter(root, data.records, locale, t, fmtInt, fmtDec);
    })
    .catch((err) => {
      console.error("Failed to load housing-wealth dataset:", err);
    });
}

function mountMap(root, data, locale, t, fmtInt, fmtDec) {
  const svg = root.querySelector("[data-map-svg]");
  const wrap = root.querySelector("[data-map-wrap]");
  const tt = root.querySelector("[data-map-tooltip]");
  const descEl = root.querySelector("[data-layer-desc]");
  const legMin = root.querySelector("[data-leg-min]");
  const legMax = root.querySelector("[data-leg-max]");
  const legBar = root.querySelector("[data-leg-bar]");
  const tabsEl = root.querySelector("[data-map-tabs]");
  if (!svg) return;

  const gMain = svgEl("g", {}, svg);
  const gProv = svgEl("g", {}, svg);
  const gInset = svgEl("g", {}, svg);
  const gLabels = svgEl("g", {}, svg);

  const [bcx, bcy] = data.meta.bruCenter;
  svgEl("line", { x1: 185, y1: 350, x2: bcx, y2: bcy, class: "hw-inset-leader" }, gInset);
  svgEl("rect", { x: 10, y: 300, width: 175, height: 165, rx: 6, class: "hw-inset-bg" }, gInset);
  const itxt = svgEl("text", { x: 20, y: 316, class: "hw-inset-title" }, gInset);
  itxt.textContent = t.bruInset;

  const pathMap = new Map();
  const pathBruMap = new Map();
  let activeLayer = "pwi";

  function showTooltip(e, r) {
    const name = localizedName(r, locale);
    const rows = [
      [t.tt.price, r.p != null ? `€${fmtInt(r.p)}` : "—"],
      [t.tt.pti, r.pti != null ? `${fmtDec(r.pti, 1)}× (#${r.r_pti})` : "—", activeLayer === "pti"],
      [t.tt.pwi, r.pwi != null ? `${fmtDec(r.pwi, 2)}× (#${r.r_pwi})` : "—", activeLayer === "pwi"],
      [t.tt.wi, r.wi != null ? `${fmtInt(r.wi)}${t.tt.medNote}` : "—"],
      [t.tt.opt, r.opt != null ? `${fmtDec(r.opt, 1)}/1k` : "—", activeLayer === "opt"],
      [t.tt.corp, r.corp != null ? `${fmtInt(r.corp)}%` : "—"],
      [t.tt.apb, r.apb != null ? `${fmtDec(r.apb, 1)}%` : "—", activeLayer === "apb"],
      [t.tt.bud, r.bud != null ? `€${fmtInt(r.bud)}` : "—", activeLayer === "bud"],
      [t.tt.rew, r.rew != null ? `€${fmtInt(r.rew)}k` : "—"],
      [t.tt.frApt, `${r.fr != null ? fmtInt(r.fr) : "—"}% / ${r.apt != null ? fmtInt(r.apt) : "—"}%`],
    ];
    tt.innerHTML = `<div class="hw-tt-head"><span class="hw-tt-name">${name}</span><span class="hw-tt-reg">${t.reg[r.rg] || ""}</span></div><div class="hw-tt-grid">${rows
      .map(([k, v, hl]) => `<span class="hw-tt-k">${k}</span><span class="hw-tt-v${hl ? " is-hl" : ""}">${v}</span>`)
      .join("")}</div>`;
    tt.style.display = "block";
    const rect = wrap.getBoundingClientRect();
    let x = e.clientX - rect.left + 14;
    let y = e.clientY - rect.top - 10;
    if (x + 250 > rect.width) x = Math.max(6, e.clientX - rect.left - 250);
    if (y + 220 > rect.height) y = Math.max(6, rect.height - 224);
    if (y < 6) y = 6;
    tt.style.left = x + "px";
    tt.style.top = y + "px";
  }

  function hideTooltip() {
    tt.style.display = "none";
  }

  for (const r of data.records) {
    if (r.d) {
      const p = svgEl("path", { d: r.d, class: "hw-muni" }, gMain);
      p.addEventListener("mousemove", (e) => showTooltip(e, r));
      p.addEventListener("mouseleave", hideTooltip);
      pathMap.set(r.nis, [p, r]);
    }
    if (r.db) {
      const pb = svgEl("path", { d: r.db, class: "hw-muni" }, gInset);
      pb.addEventListener("mousemove", (e) => showTooltip(e, r));
      pb.addEventListener("mouseleave", hideTooltip);
      pathBruMap.set(r.nis, [pb, r]);
    }
  }

  for (const pd of data.provinces) {
    svgEl("path", { d: pd, class: "hw-prov-border" }, gProv);
  }

  const callouts = [
    { nis: "31043", lbl: "Knokke-Heist", dx: 4, dy: -8, anchor: "start" },
    { nis: "44064", lbl: locale === "fr" ? "Laethem" : "Latem", dx: -8, dy: 14, anchor: "end" },
    { nis: "11039", lbl: "Schilde", dx: 8, dy: -5, anchor: "start" },
    { nis: "25119", lbl: "Lasne", dx: 10, dy: 10, anchor: "start" },
    { nis: "81003", lbl: "Attert", dx: -8, dy: 3, anchor: "end" },
  ];
  requestAnimationFrame(() => {
    for (const c of callouts) {
      const entry = pathMap.get(c.nis);
      if (!entry) continue;
      const bb = entry[0].getBBox();
      const cx = bb.x + bb.width / 2;
      const cy = bb.y + bb.height / 2;
      svgEl("circle", { cx, cy, r: 2.8, class: "hw-callout-dot" }, gLabels);
      const lbl = svgEl("text", { x: cx + c.dx, y: cy + c.dy, "text-anchor": c.anchor, class: "hw-callout-lbl" }, gLabels);
      lbl.textContent = c.lbl;
    }
  });

  function colorFor(rec, meta) {
    const v = rec[meta.key];
    if (v == null) return "var(--color-base-200)";
    return interpColor((v - meta.min) / (meta.max - meta.min), meta.stops);
  }

  function renderLayer(layerId) {
    activeLayer = layerId;
    const meta = LAYER_META[layerId];
    const txt = t.layers[layerId];
    descEl.innerHTML = txt.desc;
    legMin.textContent = txt.minLbl;
    legMax.textContent = txt.maxLbl;
    const grad = meta.stops.map(([s, c]) => `rgb(${c[0]},${c[1]},${c[2]}) ${Math.round(s * 100)}%`).join(", ");
    legBar.style.background = `linear-gradient(90deg, ${grad})`;

    for (const [p, r] of pathMap.values()) p.setAttribute("fill", colorFor(r, meta));
    for (const [p, r] of pathBruMap.values()) p.setAttribute("fill", colorFor(r, meta));

    tabsEl.querySelectorAll("[data-layer]").forEach((b) => {
      const on = b.dataset.layer === layerId;
      b.classList.toggle("is-active", on);
      b.setAttribute("aria-selected", on ? "true" : "false");
    });
  }

  tabsEl.addEventListener("click", (e) => {
    const b = e.target.closest("[data-layer]");
    if (b) renderLayer(b.dataset.layer);
  });
  renderLayer("pwi");
}

function mountRankFlip(root, records, locale, fmtDec) {
  const container = root.querySelector("[data-flip-rows]");
  if (!container) return;
  const top12 = records.filter((r) => r.r_pti && r.r_pti <= 12).sort((a, b) => a.r_pti - b.r_pti);

  for (const r of top12) {
    const dropped = r.r_pwi - r.r_pti > 80;
    const p1 = (r.r_pti / 550) * 100;
    const p2 = (r.r_pwi / 550) * 100;
    const left = Math.min(p1, p2);
    const width = Math.max(1.2, Math.abs(p2 - p1));
    const color = dropped ? "var(--color-success)" : "var(--color-error)";
    const shiftTxt = r.r_pwi > r.r_pti ? `↓${r.r_pwi - r.r_pti}` : r.r_pwi < r.r_pti ? `↑${r.r_pti - r.r_pwi}` : "—";
    const name = localizedName(r, locale);
    const row = document.createElement("div");
    row.className = "hw-flip-row";
    row.innerHTML = `
      <div class="hw-flip-name" title="${name}">${name}</div>
      <div class="hw-flip-tag ${dropped ? "is-opt" : "is-bru"}">#${r.r_pti}→#${r.r_pwi}</div>
      <div class="hw-flip-track">
        <div class="hw-flip-line" style="left:${left}%;width:${width}%;background:${color}"></div>
        <div class="hw-flip-dot-inc" style="left:${p1}%"></div>
        <div class="hw-flip-dot-wlth" style="left:${p2}%;background:${color}"></div>
      </div>
      <div class="hw-flip-val">${fmtDec(r.pwi, 2)}× <span class="muted">(${fmtDec(r.pti, 0)}×)</span></div>
      <div class="hw-flip-shift ${dropped ? "is-opt" : "is-bru"}">${shiftTxt}</div>
    `;
    container.appendChild(row);
  }
}

function mountScatter(root, records, locale, t, fmtInt, fmtDec) {
  const svg = root.querySelector("[data-scatter-svg]");
  const wrap = root.querySelector("[data-scatter-wrap]");
  const tt = root.querySelector("[data-scatter-tooltip]");
  const pill = root.querySelector("[data-stat-pill]");
  const tabsEl = root.querySelector("[data-scatter-tabs]");
  if (!svg) return;

  const valid = records.filter((r) => r.pti != null && r.p != null);
  const OFFSETS = {
    "31043": [-7, -5, "end"],   // Knokke-Heist
    "21009": [7, 4, "start"],   // Ixelles
    "44064": [-7, 9, "end"],    // Sint-Martens-Latem
    "25119": [-7, -6, "end"],   // Lasne
    "11039": [7, 4, "start"],   // Schilde
    "21016": [-7, 10, "end"],   // Uccle
    "21007": [7, 3, "start"],   // Forest
    "81003": [7, -6, "start"],  // Attert
    "56029": [7, -5, "start"],  // Froidchapelle
    "21015": [7, 4, "start"],   // Schaerbeek
  };

  function draw(modeId) {
    const m = XMODES[modeId];
    svg.innerHTML = "";
    const ML = 56, MR = 22, MT = 16, MB = 44;
    const W = 680, H = 325;
    const PW = W - ML - MR, PH = H - MT - MB;
    const yMin = 50000, yMax = 860000;
    const xScale = (v) => ML + ((v - m.min) / (m.max - m.min)) * PW;
    const yScale = (v) => MT + PH - ((v - yMin) / (yMax - yMin)) * PH;

    for (const yv of [100000, 200000, 300000, 400000, 500000, 600000, 700000, 800000]) {
      const py = yScale(yv);
      svgEl("line", { x1: ML, x2: W - MR, y1: py, y2: py, class: "hw-grid-line" }, svg);
      const lbl = svgEl("text", { x: ML - 7, y: py + 3.5, "text-anchor": "end", class: "hw-axis-lbl" }, svg);
      lbl.textContent = "€" + yv / 1000 + "k";
    }
    for (const xv of m.ticks) {
      const px = xScale(xv);
      svgEl("line", { x1: px, x2: px, y1: MT, y2: H - MB, class: "hw-grid-line" }, svg);
      const lbl = svgEl("text", { x: px, y: H - MB + 16, "text-anchor": "middle", class: "hw-axis-lbl" }, svg);
      lbl.textContent = m.fmt(xv);
    }

    const xt = svgEl("text", { x: ML + PW / 2, y: H - 6, "text-anchor": "middle", class: "hw-axis-title" }, svg);
    xt.textContent = t.xLabels[modeId];
    const yt = svgEl("text", { x: 14, y: MT + PH / 2, "text-anchor": "middle", transform: `rotate(-90 14 ${MT + PH / 2})`, class: "hw-axis-title" }, svg);
    yt.textContent = t.yTitle;

    const pts = valid.filter((r) => r[m.key] != null);
    const st = pearson(pts.map((r) => [r[m.key], r.p]));
    pill.textContent = `r = ${st.r >= 0 ? "+" : "−"}${Math.abs(st.r).toFixed(2)} · R² = ${Math.round(st.r2 * 100)}%`;

    const clamp = (xa, ya) => {
      let xx = xa, yy = ya;
      if (yy < yMin) { yy = yMin; xx = (yy - st.intercept) / st.slope; }
      if (yy > yMax) { yy = yMax; xx = (yy - st.intercept) / st.slope; }
      return [Math.max(m.min, Math.min(m.max, xx)), Math.max(yMin, Math.min(yMax, yy))];
    };
    const [pA, pB] = [clamp(m.min, st.intercept + st.slope * m.min), clamp(m.max, st.intercept + st.slope * m.max)];
    svgEl("line", { x1: xScale(pA[0]), y1: yScale(pA[1]), x2: xScale(pB[0]), y2: yScale(pB[1]), class: "hw-trend-line" }, svg);

    const sorted = [...pts].sort(
      (a, b) => (LABEL_NIS.has(a.nis) ? 2 : a.rg === "B" ? 1 : 0) - (LABEL_NIS.has(b.nis) ? 2 : b.rg === "B" ? 1 : 0)
    );
    for (const r of sorted) {
      const hl = LABEL_NIS.has(r.nis);
      const dot = svgEl("circle", {
        cx: xScale(r[m.key]),
        cy: yScale(r.p),
        r: hl ? 4.8 : r.rg === "B" ? 3.8 : 2.9,
        fill: REG_COL[r.rg],
        "fill-opacity": hl ? 0.95 : 0.62,
        class: hl ? "hw-dot is-hl" : "hw-dot",
      }, svg);
      dot.addEventListener("mousemove", (e) => {
        const name = localizedName(r, locale);
        tt.innerHTML = `<div class="hw-tt-head"><span class="hw-tt-name">${name}</span><span class="hw-tt-reg">${t.reg[r.rg]}</span></div>
          <div class="hw-tt-grid">
            <span class="hw-tt-k">${t.tt.price}</span><span class="hw-tt-v">€${fmtInt(r.p)}</span>
            <span class="hw-tt-k">${t.tt.pti}</span><span class="hw-tt-v">${fmtDec(r.pti, 1)}× (#${r.r_pti})</span>
            <span class="hw-tt-k">${t.tt.pwi}</span><span class="hw-tt-v">${fmtDec(r.pwi, 2)}× (#${r.r_pwi})</span>
            <span class="hw-tt-k">${t.tt.wi}</span><span class="hw-tt-v">${fmtInt(r.wi)}</span>
            <span class="hw-tt-k">${t.tt.opt}</span><span class="hw-tt-v">${fmtDec(r.opt, 1)}</span>
            <span class="hw-tt-k">${t.tt.apb}</span><span class="hw-tt-v">${fmtDec(r.apb, 1)}%</span>
            <span class="hw-tt-k">${t.tt.bud}</span><span class="hw-tt-v">€${fmtInt(r.bud)}</span>
          </div>`;
        tt.style.display = "block";
        const rect = wrap.getBoundingClientRect();
        let tx = e.clientX - rect.left + 12;
        let ty = e.clientY - rect.top - 10;
        if (tx + 220 > rect.width) tx = Math.max(4, e.clientX - rect.left - 224);
        if (ty + 170 > rect.height) ty = Math.max(4, rect.height - 175);
        tt.style.left = tx + "px";
        tt.style.top = ty + "px";
      });
      dot.addEventListener("mouseleave", () => { tt.style.display = "none"; });
    }

    for (const r of pts) {
      if (!LABEL_NIS.has(r.nis)) continue;
      if ((modeId === "apb" || modeId === "bud") && (r.nis === "21016" || r.nis === "21007" || r.nis === "21015")) continue;
      const cx = xScale(r[m.key]), cy = yScale(r.p);
      let [dx, dy, anc] = OFFSETS[r.nis] || [6, -6, "start"];
      if (cx > W - 95) { dx = -7; anc = "end"; }
      if (cx < ML + 65) { dx = 7; anc = "start"; }
      const lbl = svgEl("text", { x: cx + dx, y: cy + dy, "text-anchor": anc, class: "hw-pt-lbl" }, svg);
      lbl.textContent = r.nis === "44064" ? (locale === "fr" ? "Laethem" : "Latem") : localizedName(r, locale);
    }

    tabsEl.querySelectorAll("[data-x]").forEach((b) => {
      const on = b.dataset.x === modeId;
      b.classList.toggle("is-active", on);
      b.setAttribute("aria-selected", on ? "true" : "false");
    });
  }

  tabsEl.addEventListener("click", (e) => {
    const b = e.target.closest("[data-x]");
    if (b) draw(b.dataset.x);
  });
  draw("wi");
}

document.querySelectorAll("[data-housing-wealth-app]").forEach(initApp);
