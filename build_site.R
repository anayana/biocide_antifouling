# =====================================================================
#  build_site.R
#  Erzeugt eine GitHub-Pages-taugliche Seite (index.html) fuer die
#  Stellenanzeige "Wissenschaftliche*r Mitarbeiter*in - Biozide" (UBA).
#
#  Aufruf:   Rscript build_site.R
#  Benoetigt: nur Base R (keine Zusatzpakete)
#  Ergebnis:  ./index.html  ->  einfach ins GitHub-Repo pushen,
#             unter Settings > Pages > Branch: main / root aktivieren.
# =====================================================================

# ---------------------------------------------------------------------
# 1) INHALTE ALS DATEN  (hier alles anpassbar)
# ---------------------------------------------------------------------
job <- list(
  titel        = "Wissenschaftliche*r Mitarbeiter*in<br>im Fachgebiet Biozide",
  lead         = paste0("Bewerten Sie das Umweltverhalten von Bioziden - mit Schwerpunkt ",
                        "Antifouling und Materialschutz - und entwickeln Sie innovative, ",
                        "KI-gestuetzte Loesungen fuer den Umweltschutz."),
  bewerbenUrl  = "https://interamt.de/koop/app/stellensuche",
  angebotsId   = "1470959",
  kennung      = "7/IV/26",
  fristDatum   = "2026-08-09T23:59:59+02:00",   # ISO fuer Countdown
  fristAnzeige = "09.08.2026"
)

badges <- c("TVöD-Bund E 13", "Vollzeit / Teilzeit", "Hybrid · mobiles Arbeiten",
            "Befristet bis 30.06.2027", "Berufseinsteiger*innen willkommen")

facts <- list(
  c("Behörde",          "Umweltbundesamt"),
  c("Einsatzort",       "06844 Dessau-Roßlau"),
  c("Entgelt",          "TVöD-Bund E 13"),
  c("Wochenarbeitszeit","39 h"),
  c("Bewerbungsfrist",  "09.08.2026"),
  c("Besetzung",        "so bald wie möglich")
)

aufgaben <- c(
  "Bewertung des Umweltverhaltens, des Verbleibs und der Verteilung von Bioziden (Wirkstoffe und Produkte) in der Umwelt",
  "Bewertung des Gesamtrisikos von Bioziden für die Umwelt der Produktarten im Bereich Materialschutz und insbesondere Antifouling",
  "Erarbeitung von Risikominderungsmaßnahmen und Maßnahmen für die nachhaltige Verwendung von Bioziden; Ermittlung von Anwendungs-Alternativen",
  "Weiterentwicklung von Prüf- und Bewertungsgrundlagen sowie fachliche Betreuung von Forschungsvorhaben (insbesondere Antifouling)",
  "Umsetzung von Umweltinformations- und -managementkonzepten, insbesondere im Bereich Bewuchsatlas",
  "Information der wissenschaftlichen Fachwelt durch Publikationen und Fachvorträge"
)

profil_req <- c(
  "Abgeschlossenes wiss. Hochschulstudium (Master/Uni-Diplom) der Natur- oder Ingenieurwissenschaften - z.B. Chemie, Biochemie, Geoökologie, Umweltchemie, Biologie, Ökologie, Hydrologie, Geographie, Umweltingenieur- oder Umweltwissenschaften bzw. vergleichbar",
  "Erfahrung in der Umweltbewertung von Stoffen und Produkten (Verbleib, Verhalten, Umweltexposition)",
  "Erfahrung im Umgang mit GIS-Systemen",
  "Interesse an innovativen Optimierungslösungen mittels KI",
  "Selbstständige, eigenverantwortliche Arbeitsweise",
  "Sehr gute Kommunikationsfähigkeit, Genderkompetenz und Teamfähigkeit",
  "Sehr gute Deutsch- und gute Englischkenntnisse in Wort und Schrift"
)

profil_nice <- c(
  "Kenntnisse im Aufbau und in der Pflege von Datenbanken, Bilderkennungssoftware o.ä.",
  "Kenntnisse im Bereich der Biozide"
)

benefits <- list(
  c("\U0001F3E1", "Flexibel arbeiten",     "Mobiles Arbeiten, Gleitzeit, Teilzeitmöglichkeiten und echte Vereinbarkeit von Beruf und Privatleben."),
  c("\U0001F6E1️", "Sicherheit",       "Tarifvertraglich geregeltes Entgelt inkl. Leistungsentgelt, Altersvorsorge und Jahressonderzahlung."),
  c("\U0001F91D", "Offene Kultur",          "Gesundheitsförderndes Umfeld in einer kommunikativen, diversitätsgeprägten Arbeitskultur."),
  c("\U0001F4C8", "Persönliches Wachstum","Vielfältige fachliche und persönliche Fortbildungs- und Qualifizierungsoptionen."),
  c("\U0001F9ED", "Begleitete Einarbeitung","In einem motivierten, kreativen Team mit strukturierter Einarbeitung."),
  c("\U0001F686", "Jobticket",              "Möglichkeit zum Erwerb eines Jobtickets für den Arbeitsweg.")
)

details <- list(
  c("Angebots-ID",       "1470959"),
  c("Kennung",           "7/IV/26"),
  c("Anzahl Stellen",    "1"),
  c("Dienstverhältnis",  "Arbeitnehmer*in"),
  c("Dienstort",         "Hybrid"),
  c("Befristung",        "bis 30.06.2027 (Vertretung)"),
  c("Teilzeit / Vollzeit","beides möglich"),
  c("Einsatzort",        "Wörlitzer Platz 1, Dessau-Roßlau")
)

contacts <- list(
  list(ini="NL", role="Bewerbungsprozess", name="Frau Nicole Liebchen", org="Umweltbundesamt",
       lines=c('<a href="tel:+4934021032828">+49 340 2103 2828</a>')),
  list(ini="MA", role="Fachfragen",        name="Frau Maren Ahting",    org="Umweltbundesamt",
       lines=c('<a href="mailto:maren.ahting@uba.de">maren.ahting@uba.de</a>',
               '<a href="tel:+493403014">+49 340 3014</a>'))
)

# ---------------------------------------------------------------------
# 2) KLEINE RENDER-HELFER
# ---------------------------------------------------------------------
li_clean <- function(items) paste0('<li>', items, '</li>', collapse = "\n        ")

render_badges <- function(x) paste0('<span class="badge">', x, '</span>', collapse = "\n      ")

render_facts <- function(lst) paste0(
  '<div class="fact"><span class="k">', vapply(lst, `[`, "", 1),
  '</span><span class="v">', vapply(lst, `[`, "", 2), '</span></div>',
  collapse = "\n        ")

render_benefits <- function(lst) paste0(vapply(lst, function(b) sprintf(
  '<div class="benefit"><div class="emoji">%s</div><h3>%s</h3><p>%s</p></div>',
  b[1], b[2], b[3]), ""), collapse = "\n      ")

render_contacts <- function(lst) paste0(vapply(lst, function(c) paste0(
  '<div class="contact"><div class="avatar">', c$ini, '</div><div>',
  '<div class="role">', c$role, '</div>',
  '<div class="cname">', c$name, '</div>',
  '<div style="color:var(--muted);font-size:.88rem;margin:2px 0 6px">', c$org, '</div>',
  paste(c$lines, collapse = "<br>"),
  '</div></div>'), ""), collapse = "\n      ")

# ---------------------------------------------------------------------
# 3) HTML-TEMPLATE  (CSS als R-Raw-String, daher kein Escaping noetig)
# ---------------------------------------------------------------------
css <- r"---(
  :root{
    --green:#0f7b3e;--green-dark:#0a5c2e;--green-light:#e7f4ec;--ink:#1b2b22;
    --muted:#5c6b63;--bg:#f4f7f5;--card:#ffffff;--line:#dbe6de;--accent:#f2a900;
    --radius:16px;--shadow:0 4px 20px rgba(15,123,62,.08);
  }
  *{box-sizing:border-box}
  html{scroll-behavior:smooth}
  body{margin:0;font-family:"Segoe UI",system-ui,-apple-system,Roboto,Helvetica,Arial,sans-serif;background:var(--bg);color:var(--ink);line-height:1.6}
  a{color:inherit}
  .wrap{max-width:1060px;margin:0 auto;padding:0 20px}
  .topbar{background:var(--green-dark);color:#fff;font-size:.82rem}
  .topbar .wrap{display:flex;justify-content:space-between;align-items:center;gap:12px;height:40px;flex-wrap:wrap}
  header.hero{background:linear-gradient(135deg,var(--green) 0%,var(--green-dark) 100%);color:#fff;position:relative;overflow:hidden}
  header.hero::after{content:"";position:absolute;right:-80px;top:-80px;width:340px;height:340px;background:radial-gradient(circle,rgba(255,255,255,.14),transparent 70%);border-radius:50%}
  .hero .wrap{padding:46px 20px 54px;position:relative;z-index:1}
  .agency{display:flex;align-items:center;gap:12px;margin-bottom:26px}
  .agency .logo{width:46px;height:46px;border-radius:12px;background:#fff;color:var(--green-dark);display:grid;place-items:center;font-weight:800;font-size:1.15rem;letter-spacing:-1px}
  .agency .name{font-weight:600;font-size:1rem;opacity:.95}
  .agency .name small{display:block;font-weight:400;font-size:.78rem;opacity:.8}
  .badges{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:18px}
  .badge{background:rgba(255,255,255,.16);border:1px solid rgba(255,255,255,.28);padding:5px 12px;border-radius:999px;font-size:.78rem;font-weight:500}
  h1{font-size:clamp(1.7rem,4vw,2.7rem);line-height:1.15;margin:.2em 0 .35em;font-weight:800}
  .hero p.lead{font-size:1.08rem;max-width:620px;opacity:.95;margin:0 0 26px}
  .hero-cta{display:flex;flex-wrap:wrap;gap:12px;align-items:center}
  .btn{display:inline-flex;align-items:center;gap:8px;border:none;cursor:pointer;padding:13px 22px;border-radius:999px;font-size:.96rem;font-weight:700;text-decoration:none;transition:.2s}
  .btn-primary{background:var(--accent);color:#3a2a00}
  .btn-primary:hover{transform:translateY(-2px);box-shadow:0 8px 22px rgba(242,169,0,.4)}
  .btn-ghost{background:rgba(255,255,255,.14);color:#fff;border:1px solid rgba(255,255,255,.4)}
  .btn-ghost:hover{background:rgba(255,255,255,.24)}
  .countdown{display:flex;gap:10px;margin-top:26px;flex-wrap:wrap}
  .cd-box{background:rgba(255,255,255,.14);border:1px solid rgba(255,255,255,.25);border-radius:12px;padding:10px 16px;text-align:center;min-width:74px}
  .cd-box b{display:block;font-size:1.5rem;font-weight:800;line-height:1}
  .cd-box span{font-size:.7rem;text-transform:uppercase;letter-spacing:.5px;opacity:.85}
  .cd-label{font-size:.82rem;opacity:.85;margin-top:14px}
  .facts{margin-top:-28px;position:relative;z-index:2}
  .facts .grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:14px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);box-shadow:var(--shadow);padding:22px}
  .fact{display:flex;flex-direction:column;gap:2px}
  .fact .k{font-size:.74rem;text-transform:uppercase;letter-spacing:.4px;color:var(--muted);font-weight:600}
  .fact .v{font-size:1rem;font-weight:700;color:var(--green-dark)}
  main{padding:54px 0}
  section{margin-bottom:46px}
  h2{font-size:1.5rem;margin:0 0 6px;display:flex;align-items:center;gap:10px}
  h2 .ic{width:34px;height:34px;border-radius:9px;background:var(--green-light);color:var(--green-dark);display:grid;place-items:center;font-size:1.1rem;flex:none}
  .sec-sub{color:var(--muted);margin:0 0 22px;font-size:.98rem}
  .card{background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:24px;box-shadow:var(--shadow)}
  ul.clean{list-style:none;padding:0;margin:0;display:grid;gap:12px}
  ul.clean li{position:relative;padding-left:30px}
  ul.clean li::before{content:"";position:absolute;left:0;top:9px;width:14px;height:14px;border-radius:4px;background:var(--green-light);border:2px solid var(--green)}
  .two-col{display:grid;grid-template-columns:1fr 1fr;gap:22px}
  @media(max-width:760px){.two-col{grid-template-columns:1fr}}
  .benefits{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:16px}
  .benefit{background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:20px}
  .benefit .emoji{font-size:1.5rem}
  .benefit h3{margin:8px 0 4px;font-size:1.02rem}
  .benefit p{margin:0;color:var(--muted);font-size:.92rem}
  .contacts{display:grid;grid-template-columns:1fr 1fr;gap:18px}
  @media(max-width:640px){.contacts{grid-template-columns:1fr}}
  .contact{background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:22px;display:flex;gap:14px;align-items:flex-start}
  .avatar{width:48px;height:48px;border-radius:50%;background:var(--green);color:#fff;display:grid;place-items:center;font-weight:700;flex:none}
  .contact .role{font-size:.78rem;color:var(--muted);text-transform:uppercase;letter-spacing:.4px}
  .contact .cname{font-weight:700;font-size:1.05rem}
  .contact a{color:var(--green-dark);text-decoration:none;font-size:.92rem;word-break:break-word}
  .contact a:hover{text-decoration:underline}
  .apply-band{background:linear-gradient(135deg,var(--green) 0%,var(--green-dark) 100%);color:#fff;border-radius:22px;padding:40px 30px;text-align:center}
  .apply-band h2{justify-content:center;color:#fff}
  .apply-band h2 .ic{background:rgba(255,255,255,.18);color:#fff}
  .apply-band p{opacity:.95;max-width:520px;margin:6px auto 22px}
  footer{background:var(--green-dark);color:#cfe6d8;font-size:.85rem;padding:28px 0}
  footer .wrap{display:flex;justify-content:space-between;gap:16px;flex-wrap:wrap}
  footer a{color:#cfe6d8}
  .pill-deadline{display:inline-flex;align-items:center;gap:7px;background:rgba(255,255,255,.16);color:#fff;padding:6px 14px;border-radius:999px;font-weight:700;font-size:.85rem}
  .sticky-apply{position:fixed;bottom:14px;left:0;right:0;display:none;justify-content:center;z-index:50;padding:0 16px}
  .sticky-apply a{width:100%;max-width:520px;justify-content:center;box-shadow:0 6px 24px rgba(0,0,0,.25)}
  @media(max-width:700px){.sticky-apply{display:flex}}
)---"

html <- paste0(
'<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Wissenschaftliche*r Mitarbeiter*in - Biozide | Umweltbundesamt</title>
<style>', css, '</style>
</head>
<body>

<div class="topbar">
  <div class="wrap">
    <span>INTERAMT · Karriereportal des öffentlichen Dienstes</span>
    <span>Angebots-ID ', job$angebotsId, ' · Kennung ', job$kennung, '</span>
  </div>
</div>

<header class="hero">
  <div class="wrap">
    <div class="agency">
      <div class="logo">UBA</div>
      <div class="name">Umweltbundesamt
        <small>Fachgebiet IV 1.2 „Biozide“ · Dessau-Roßlau</small>
      </div>
    </div>
    <div class="badges">
      ', render_badges(badges), '
    </div>
    <h1>', job$titel, '</h1>
    <p class="lead">', job$lead, '</p>
    <div class="hero-cta">
      <a class="btn btn-primary" href="', job$bewerbenUrl, '" target="_blank" rel="noopener">Jetzt online bewerben →</a>
      <a class="btn btn-ghost" href="#aufgaben">Stelle ansehen</a>
    </div>
    <div class="cd-label">Bewerbungsfrist läuft ab in:</div>
    <div class="countdown" id="countdown" aria-live="polite">
      <div class="cd-box"><b id="cd-d">–</b><span>Tage</span></div>
      <div class="cd-box"><b id="cd-h">–</b><span>Std</span></div>
      <div class="cd-box"><b id="cd-m">–</b><span>Min</span></div>
      <div class="cd-box"><b id="cd-s">–</b><span>Sek</span></div>
    </div>
  </div>
</header>

<div class="facts">
  <div class="wrap">
    <div class="grid">
        ', render_facts(facts), '
    </div>
  </div>
</div>

<main class="wrap">

  <section id="aufgaben">
    <h2><span class="ic">\U0001F9EA</span> Ihre Aufgaben</h2>
    <p class="sec-sub">Umweltbewertung und Risikominderung von Bioziden - im Fokus: Antifouling und Materialschutz.</p>
    <div class="card">
      <ul class="clean">
        ', li_clean(aufgaben), '
      </ul>
    </div>
  </section>

  <section id="profil">
    <h2><span class="ic">\U0001F393</span> Ihr Profil</h2>
    <p class="sec-sub">Das bringen Sie mit - Wünschenswertes ist ausdrücklich kein Muss.</p>
    <div class="two-col">
      <div class="card">
        <strong style="display:block;margin-bottom:14px;color:var(--green-dark)">Erforderlich</strong>
        <ul class="clean">
        ', li_clean(profil_req), '
        </ul>
      </div>
      <div class="card">
        <strong style="display:block;margin-bottom:14px;color:var(--green-dark)">Wünschenswert</strong>
        <ul class="clean">
        ', li_clean(profil_nice), '
        </ul>
        <div style="margin-top:22px;padding:16px;background:var(--green-light);border-radius:12px;font-size:.92rem;color:var(--green-dark)">
          ♿ Menschen mit Schwerbehinderung sind besonders willkommen. Berufseinsteiger*innen werden ausdrücklich zur Bewerbung ermutigt.
        </div>
      </div>
    </div>
  </section>

  <section id="benefits">
    <h2><span class="ic">✨</span> Darauf können Sie sich freuen</h2>
    <p class="sec-sub">Die Sicherheit des öffentlichen Dienstes trifft auf einen modernen, flexiblen Arbeitsplatz.</p>
    <div class="benefits">
      ', render_benefits(benefits), '
    </div>
  </section>

  <section id="details">
    <h2><span class="ic">\U0001F4CB</span> Details zur Stelle</h2>
    <div class="card">
      <div class="benefits" style="gap:14px">
        ', render_facts(details), '
      </div>
    </div>
  </section>

  <section id="kontakt">
    <h2><span class="ic">\U0001F4DE</span> Ansprechpersonen</h2>
    <p class="sec-sub">Fragen zur Stelle oder zum Bewerbungsprozess? Melden Sie sich gern.</p>
    <div class="contacts">
      ', render_contacts(contacts), '
    </div>
  </section>

  <section>
    <div class="apply-band">
      <h2><span class="ic">\U0001F680</span> Bereit für den nächsten Schritt?</h2>
      <p>Bewerben Sie sich online über INTERAMT. <span class="pill-deadline">⏳ Frist: ', job$fristAnzeige, '</span></p>
      <a class="btn btn-primary" href="', job$bewerbenUrl, '" target="_blank" rel="noopener">Online bewerben →</a>
    </div>
  </section>

</main>

<footer>
  <div class="wrap">
    <span>Umweltbundesamt · Wörlitzer Platz 1 · 06844 Dessau-Roßlau · <a href="https://www.umweltbundesamt.de/" target="_blank" rel="noopener">umweltbundesamt.de</a></span>
    <span>Quelle: INTERAMT · Angebots-ID ', job$angebotsId, '</span>
  </div>
</footer>

<div class="sticky-apply">
  <a class="btn btn-primary" href="', job$bewerbenUrl, '" target="_blank" rel="noopener">Jetzt bewerben · Frist ', job$fristAnzeige, '</a>
</div>

<script>
  const deadline = new Date("', job$fristDatum, '").getTime();
  const el = {d:document.getElementById("cd-d"),h:document.getElementById("cd-h"),m:document.getElementById("cd-m"),s:document.getElementById("cd-s")};
  function pad(n){return String(n).padStart(2,"0")}
  function tick(){
    const now = Date.now();
    let diff = Math.max(0, deadline - now);
    const d = Math.floor(diff/86400000); diff -= d*86400000;
    const h = Math.floor(diff/3600000);  diff -= h*3600000;
    const m = Math.floor(diff/60000);    diff -= m*60000;
    const s = Math.floor(diff/1000);
    el.d.textContent = d; el.h.textContent = pad(h);
    el.m.textContent = pad(m); el.s.textContent = pad(s);
    if(deadline - now <= 0){
      document.getElementById("countdown").innerHTML =
        \'<div class="cd-box" style="min-width:auto;padding:12px 20px"><b style="font-size:1rem">Bewerbungsfrist abgelaufen</b></div>\';
    }
  }
  tick(); setInterval(tick,1000);
</script>
</body>
</html>')

# ---------------------------------------------------------------------
# 4) SCHREIBEN (UTF-8)
# ---------------------------------------------------------------------
con <- file("index.html", open = "w", encoding = "UTF-8")
writeLines(html, con, useBytes = FALSE)
close(con)
cat("index.html erzeugt (", nchar(html), " Zeichen ). Bereit fuer GitHub Pages.\n", sep = "")
