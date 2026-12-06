defmodule BrusselsWtfWeb.HousingWealthNotePage do
  @moduledoc """
  Trilingual standalone data note examining Belgian municipal house prices
  against wealth, corporate tax-optimization vehicles, and municipal budgets,
  extending BelCharts' 2024 price-to-income map with official Statbel 2024–2026
  administrative registers.
  """
  use BrusselsWtfWeb, :dstar_page

  @resource_path "/notes/housing-wealth"

  @impl Dstar.Page
  def mount(conn, params) do
    locale = BrusselsWtfWeb.Locale.resolve(conn, params)

    assign(conn,
      locale: locale,
      html_lang: locale,
      resource_path: @resource_path,
      page_title: text(locale, :page_title),
      meta_description: BrusselsWtfWeb.PublicDescription.fixed(:housing_wealth_note, locale),
      data_src: BrusselsWtfWeb.Endpoint.static_path("/data/belgium-housing-wealth-2024.json")
    )
  end

  @impl Dstar.Page
  def render(assigns) do
    ~H"""
    <BrusselsWtfWeb.PublicShell.header
      locale={@locale}
      reader_back={true}
      current={@resource_path}
      lang_href={fn code -> "#{@resource_path}?lang=#{code}" end}
    />
    <main id="content" class="site-container hw-page py-6 sm:py-10" tabindex="-1">
      <header class="hw-hero border-b-2 border-base-content pb-6">
        <div class="hw-kicker">
          <span class="hw-badge">{text(@locale, :badge)}</span>
          <span class="muted text-xs">{text(@locale, :dateline)}</span>
        </div>
        <h1 class="display display-lg mt-3">{text(@locale, :headline)}</h1>
        <p class="measure mt-3 text-base leading-7">{text(@locale, :standfirst)}</p>
        <p class="measure muted mt-3 text-xs leading-5">{text(@locale, :scope_note)}</p>
      </header>

      <section class="hw-kpis mt-6" aria-label={text(@locale, :kpi_aria)}>
        <div class="hw-kpi">
          <div class="hw-kpi-val">7.6×</div>
          <div class="hw-kpi-lbl">{text(@locale, :kpi_mgmt)}</div>
        </div>
        <div class="hw-kpi">
          <div class="hw-kpi-val hw-neg">−0.61</div>
          <div class="hw-kpi-lbl">{text(@locale, :kpi_apb)}</div>
        </div>
        <div class="hw-kpi">
          <div class="hw-kpi-val">1.74×</div>
          <div class="hw-kpi-lbl">{text(@locale, :kpi_budget)}</div>
        </div>
        <div class="hw-kpi">
          <div class="hw-kpi-val hw-muted-val">+29%</div>
          <div class="hw-kpi-lbl">{text(@locale, :kpi_income)}</div>
        </div>
      </section>

      <div
        id="housing-wealth-root"
        data-housing-wealth-app
        data-src={@data_src}
        data-locale={@locale}
      >
        <section class="hw-section mt-8" aria-labelledby="hw-map-heading">
          <div class="hw-sec-head">
            <h2 id="hw-map-heading" class="display display-md">{text(@locale, :map_heading)}</h2>
            <p class="muted mt-1 text-sm">{text(@locale, :map_sub)}</p>
          </div>

          <div class="hw-tabs mt-4" data-map-tabs role="tablist">
            <button
              type="button"
              role="tab"
              aria-selected="true"
              class="hw-tab is-active"
              data-layer="pwi"
            >
              {text(@locale, :tab_pwi)}
            </button>
            <button type="button" role="tab" aria-selected="false" class="hw-tab" data-layer="pti">
              {text(@locale, :tab_pti)}
            </button>
            <button type="button" role="tab" aria-selected="false" class="hw-tab" data-layer="opt">
              {text(@locale, :tab_opt)}
            </button>
            <button type="button" role="tab" aria-selected="false" class="hw-tab" data-layer="apb">
              {text(@locale, :tab_apb)}
            </button>
            <button type="button" role="tab" aria-selected="false" class="hw-tab" data-layer="bud">
              {text(@locale, :tab_bud)}
            </button>
          </div>

          <div class="hw-meta-bar mt-3">
            <p class="hw-layer-desc text-sm" data-layer-desc></p>
            <div class="hw-legend">
              <span data-leg-min></span>
              <div class="hw-legend-bar" data-leg-bar></div>
              <span data-leg-max></span>
            </div>
          </div>

          <div class="hw-panel mt-3">
            <div class="hw-map-wrap" data-map-wrap>
              <svg
                class="hw-map-svg"
                data-map-svg
                viewBox="0 0 660 480"
                preserveAspectRatio="xMidYMid meet"
                role="img"
                aria-label={text(@locale, :map_heading)}
              ></svg>
              <div class="hw-tooltip" data-map-tooltip></div>
            </div>
            <noscript>
              <p class="muted p-4 text-sm">{text(@locale, :noscript_msg)}</p>
            </noscript>
          </div>

          <div class="hw-panel mt-5 p-4 sm:p-5">
            <h3 class="text-base font-bold">{text(@locale, :flip_heading)}</h3>
            <p class="muted mt-1 text-xs leading-5">{text(@locale, :flip_sub)}</p>
            <div class="hw-flip-legend mt-3">
              <span class="hw-fl-item">
                <span class="hw-fl-dot hw-dot-inc"></span>{text(@locale, :flip_leg_inc)}
              </span>
              <span class="hw-fl-item">
                <span class="hw-fl-dot hw-dot-opt"></span>{text(@locale, :flip_leg_opt)}
              </span>
              <span class="hw-fl-item">
                <span class="hw-fl-dot hw-dot-bru"></span>{text(@locale, :flip_leg_bru)}
              </span>
            </div>
            <div class="hw-flip-rows mt-3" data-flip-rows></div>
          </div>
        </section>

        <section class="hw-prose mt-10 border-t-2 border-base-content pt-6">
          <h2 class="display display-md">{text(@locale, :sec1_title)}</h2>
          <p class="measure mt-3 leading-7">{text(@locale, :sec1_p1)}</p>
          <ul class="measure mt-3 list-disc space-y-2 pl-5 leading-6">
            <li><strong>{text(@locale, :sec1_b1_head)}</strong> {text(@locale, :sec1_b1_body)}</li>
            <li><strong>{text(@locale, :sec1_b2_head)}</strong> {text(@locale, :sec1_b2_body)}</li>
            <li><strong>{text(@locale, :sec1_b3_head)}</strong> {text(@locale, :sec1_b3_body)}</li>
          </ul>
        </section>

        <section class="hw-section mt-8" aria-labelledby="hw-scatter-heading">
          <div class="hw-panel p-4 sm:p-5">
            <div class="hw-scatter-head">
              <div>
                <h2 id="hw-scatter-heading" class="text-base font-bold">
                  {text(@locale, :scatter_heading)}
                </h2>
                <p class="muted mt-0.5 text-xs">{text(@locale, :scatter_sub)}</p>
              </div>
              <div class="hw-stat-pill" data-stat-pill>r = +0.82 · R² = 68%</div>
            </div>

            <div class="hw-tabs mt-3" data-scatter-tabs role="tablist">
              <button
                type="button"
                role="tab"
                aria-selected="true"
                class="hw-tab is-active"
                data-x="wi"
              >
                {text(@locale, :x_wi)}
              </button>
              <button type="button" role="tab" aria-selected="false" class="hw-tab" data-x="opt">
                {text(@locale, :x_opt)}
              </button>
              <button type="button" role="tab" aria-selected="false" class="hw-tab" data-x="apb">
                {text(@locale, :x_apb)}
              </button>
              <button type="button" role="tab" aria-selected="false" class="hw-tab" data-x="bud">
                {text(@locale, :x_bud)}
              </button>
              <button type="button" role="tab" aria-selected="false" class="hw-tab" data-x="inc">
                {text(@locale, :x_inc)}
              </button>
            </div>

            <div class="hw-reg-legend mt-2">
              <span class="hw-fl-item">
                <span class="hw-fl-dot" style="background:#2563eb"></span>{text(@locale, :reg_fla)}
              </span>
              <span class="hw-fl-item">
                <span class="hw-fl-dot" style="background:#d97706"></span>{text(@locale, :reg_wal)}
              </span>
              <span class="hw-fl-item">
                <span class="hw-fl-dot" style="background:#dc2626"></span>{text(@locale, :reg_bru)}
              </span>
              <span class="muted ml-auto text-xs">{text(@locale, :hover_hint)}</span>
            </div>

            <div class="hw-scatter-wrap mt-2" data-scatter-wrap>
              <svg
                class="hw-scatter-svg"
                data-scatter-svg
                viewBox="0 0 680 325"
                preserveAspectRatio="xMidYMid meet"
                role="img"
                aria-label={text(@locale, :scatter_heading)}
              ></svg>
              <div class="hw-tooltip" data-scatter-tooltip></div>
            </div>
          </div>

          <div class="hw-panel mt-5 p-4 sm:p-5">
            <h3 class="text-base font-bold">{text(@locale, :corr_heading)}</h3>
            <p class="muted mt-0.5 text-xs">{text(@locale, :corr_sub)}</p>
            <div class="hw-corr-list mt-3" data-corr-list></div>
            <div class="hw-r2-strip mt-4 pt-3">
              <div class="hw-r2-box">
                <div class="hw-r2-num muted">21% R²</div>
                <div class="hw-r2-txt">{text(@locale, :r2_1)}</div>
              </div>
              <div class="hw-r2-box">
                <div class="hw-r2-num">75% R²</div>
                <div class="hw-r2-txt">{text(@locale, :r2_2)}</div>
              </div>
              <div class="hw-r2-box">
                <div class="hw-r2-num hw-pos">85% R²</div>
                <div class="hw-r2-txt">{text(@locale, :r2_3)}</div>
              </div>
            </div>
          </div>
        </section>

        <section class="hw-prose mt-10 border-t-2 border-base-content pt-6">
          <h2 class="display display-md">{text(@locale, :sec2_title)}</h2>
          <p class="measure mt-3 leading-7">{text(@locale, :sec2_p1)}</p>
          <p class="measure mt-3 leading-7">{text(@locale, :sec2_p2)}</p>
        </section>

        <section class="hw-prose mt-10 border-t-2 border-base-content pt-6">
          <h2 class="display display-md">{text(@locale, :sec3_title)}</h2>
          <p class="measure mt-3 leading-7">{text(@locale, :sec3_p1)}</p>

          <div class="hw-table-wrap mt-4">
            <table class="hw-table">
              <thead>
                <tr>
                  <th>{text(@locale, :th_group)}</th>
                  <th>{text(@locale, :th_communes)}</th>
                  <th>{text(@locale, :th_income_why)}</th>
                  <th>{text(@locale, :th_wealth_shift)}</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td class="font-semibold">{text(@locale, :row_opt_group)}</td>
                  <td>{text(@locale, :row_opt_communes)}</td>
                  <td>{text(@locale, :row_opt_why)}</td>
                  <td>{text(@locale, :row_opt_shift)}</td>
                </tr>
                <tr>
                  <td class="font-semibold">{text(@locale, :row_bru_group)}</td>
                  <td>{text(@locale, :row_bru_communes)}</td>
                  <td>{text(@locale, :row_bru_why)}</td>
                  <td>{text(@locale, :row_bru_shift)}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </section>

        <section class="hw-prose mt-10 border-t-2 border-base-content pt-6">
          <h2 class="display display-md">{text(@locale, :meth_title)}</h2>
          <p class="measure mt-3 text-sm leading-6">{text(@locale, :meth_p1)}</p>
          <p class="measure mt-3 text-sm leading-6">{text(@locale, :meth_p2)}</p>
          <ul class="measure mt-4 space-y-1.5 text-sm">
            <li>
              <a
                href="https://realestate.belcharts.be/en/affordability"
                class="underline"
                rel="noopener noreferrer"
              >
                BelCharts — House prices against income in Belgium (2024) &amp; APB / property tax tables (2026)
              </a>
            </li>
            <li>
              <a
                href="https://statbel.fgov.be/en/open-data/fiscal-statistics-income"
                class="underline"
                rel="noopener noreferrer"
              >
                Statbel — Fiscal statistics on income (TF_PSNL_INC_TAX_MUNTY, 2024)
              </a>
            </li>
            <li>
              <a
                href="https://statbel.fgov.be/en/themes/housing/real-estate"
                class="underline"
                rel="noopener noreferrer"
              >
                Statbel — Real estate prices by municipality &amp; dwelling type (2024–2025)
              </a>
            </li>
            <li>
              <a
                href="https://statbel.fgov.be/nl/open-data/bodembezetting-volgens-het-kadasterregister"
                class="underline"
                rel="noopener noreferrer"
              >
                Statbel / FPS Finance — Land use &amp; cadastral income register (2025) &amp; Building stock (2026)
              </a>
            </li>
            <li>
              <a
                href="https://statbel.fgov.be/en/open-data/enterprises-subject-vat-according-legal-form"
                class="underline"
                rel="noopener noreferrer"
              >
                Statbel — VAT-registered enterprises by legal form and NACE-BEL (2024)
              </a>
            </li>
            <li>
              <a
                href="https://statbel.fgov.be/en/themes/datalab/administrative-disposable-income"
                class="underline"
                rel="noopener noreferrer"
              >
                Statbel DataLab — Administrative equivalised disposable income (2024)
              </a>
            </li>
          </ul>
        </section>
      </div>
    </main>
    <BrusselsWtfWeb.PublicationComponents.footer locale={@locale} />
    <script defer phx-track-static type="text/javascript" src={~p"/assets/js/housing_wealth_note.js"}>
    </script>
    """
  end

  defp text("fr", :page_title),
    do: "Prix des maisons, patrimoine et optimisation fiscale en Belgique — brussels.wtf"

  defp text("nl", :page_title),
    do: "Huizenprijzen, vermogen en fiscale optimalisatie in België — brussels.wtf"

  defp text(_, :page_title),
    do: "Belgian house prices, wealth & tax optimization — brussels.wtf"

  defp text("fr", :badge), do: "Note de données · Belgique"
  defp text("nl", :badge), do: "Datanotitie · België"
  defp text(_, :badge), do: "Data note · Belgium"

  defp text("fr", :dateline), do: "Statbel 2024–2026 · 565 communes (550 classées)"
  defp text("nl", :dateline), do: "Statbel 2024–2026 · 565 gemeenten (550 gerangschikt)"
  defp text(_, :dateline), do: "Statbel 2024–2026 · 565 municipalities (550 ranked)"

  defp text("fr", :headline),
    do:
      "Ce que le ratio prix/revenu cache : patrimoine, sociétés de management et budgets communaux"

  defp text("nl", :headline),
    do: "Wat prijs-tot-inkomen verbergt: vermogen, managementvennootschappen en gemeentebudgetten"

  defp text(_, :headline),
    do: "What price-to-income hides: wealth, management companies, and municipal tax havens"

  defp text("fr", :standfirst),
    do:
      "La carte d’accessibilité de BelCharts divise le prix médian des maisons par le revenu net imposable médian. En croisant les 565 communes belges avec le cadastre, les sociétés TVA par code NACE et la fiscalité locale, un tout autre paysage apparaît — qui coupe en deux les communes bruxelloises suivies par brussels.wtf."

  defp text("nl", :standfirst),
    do:
      "De betaalbaarheidskaart van BelCharts deelt de mediane huizenprijs door het mediaan netto belastbaar inkomen. Wie alle 565 Belgische gemeenten koppelt aan kadaster, btw-vennootschappen per NACE-code en lokale belastingen, ziet een totaal ander beeld — dat ook de Brusselse gemeenten op brussels.wtf scherp opsplitst."

  defp text(_, :standfirst),
    do:
      "BelCharts’ viral affordability map divides median house prices by median net taxable income. Cross-checking all 565 Belgian municipalities against cadastral wealth, VAT corporate registers, and local tax rates reveals a very different map — and splits the exact Brussels communes covered by brussels.wtf right down the middle."

  defp text("fr", :scope_note),
    do:
      "Note hors-série : cette analyse porte sur l’ensemble de la Belgique à partir des données ouvertes de Statbel et BelCharts. Elle éclaire le contexte fiscal des communes couvertes par brussels.wtf (Ixelles, Uccle, Forest et Bruxelles-Ville) sans relever du registre des conseils communaux."

  defp text("nl", :scope_note),
    do:
      "Achtergrondnotitie: deze analyse bestrijkt heel België op basis van open data van Statbel en BelCharts. Ze schetst de fiscale context van de gemeenten op brussels.wtf (Elsene, Ukkel, Vorst en Brussel-Stad) en staat los van de gemeenteraadsverslagen."

  defp text(_, :scope_note),
    do:
      "Standalone note: this analysis covers all of Belgium using official Statbel open data and BelCharts tables. It provides fiscal context for the four communes brussels.wtf tracks (Ixelles, Uccle, Forest, and City of Brussels) and sits outside the municipal council record."

  defp text("fr", :kpi_aria), do: "Chiffres clés"
  defp text("nl", :kpi_aria), do: "Kerncijfers"
  defp text(_, :kpi_aria), do: "Headline figures"

  defp text("fr", :kpi_mgmt),
    do: "Plus de sociétés de management/1 000 hab. dans le top 10 % le plus cher vs le bas 10 %"

  defp text("nl", :kpi_mgmt),
    do: "Meer managementvennootschappen/1.000 inw. in duurste 10% vs goedkoopste 10%"

  defp text(_, :kpi_mgmt),
    do: "More management companies/1k pop in priciest 10% vs cheapest 10% communes"

  defp text("fr", :kpi_apb),
    do:
      "Corrélation entre prix des maisons et taxe communale IPP (plus c’est cher, moins on taxe)"

  defp text("nl", :kpi_apb),
    do: "Correlatie tussen huizenprijs en gemeentebelasting APB (duurder = lager tarief)"

  defp text(_, :kpi_apb),
    do: "Correlation between house price and municipal income tax rate (APB %)"

  defp text("fr", :kpi_budget),
    do:
      "Budget fiscal propre par habitant plus élevé (top 10 % vs bas 10 %, malgré des taux plus bas)"

  defp text("nl", :kpi_budget),
    do:
      "Hoger eigen fiscaal budget per inwoner (duurste vs goedkoopste 10%, ondanks lagere tarieven)"

  defp text(_, :kpi_budget),
    do: "Fatter commune core tax budget/capita in top vs bottom 10% (despite lower rates)"

  defp text("fr", :kpi_income),
    do:
      "Seulement +29 % de revenu médian imposable entre les communes les plus chères et moins chères"

  defp text("nl", :kpi_income),
    do: "Slechts +29% hoger mediaan belastbaar inkomen tussen duurste en goedkoopste 10%"

  defp text(_, :kpi_income),
    do: "Only +29% higher median taxable income between priciest and cheapest 10%"

  defp text("fr", :map_heading), do: "La même carte, face au patrimoine"
  defp text("nl", :map_heading), do: "Dezelfde kaart, afgezet tegen vermogen"
  defp text(_, :map_heading), do: "The same map, measured against wealth"

  defp text("fr", :map_sub),
    do:
      "Basculez entre le ratio Prix ÷ Patrimoine, la carte originale de BelCharts (Prix ÷ Revenu), les sociétés d’optimisation, la taxe communale (IPP) et le budget fiscal propre par habitant."

  defp text("nl", :map_sub),
    do:
      "Schakel tussen Prijs ÷ Vermogen, de originele BelCharts-kaart (Prijs ÷ Inkomen), fiscale optimalisatievennootschappen, gemeentebelasting (APB) en gemeentebudget per inwoner."

  defp text(_, :map_sub),
    do:
      "Toggle the exact 565-municipality map between Price ÷ Wealth, BelCharts’ original Price ÷ Income, tax-optimization company density, municipal income tax rates (APB), and commune tax budgets."

  defp text("fr", :tab_pwi), do: "Prix ÷ Patrimoine"
  defp text("nl", :tab_pwi), do: "Prijs ÷ Vermogen"
  defp text(_, :tab_pwi), do: "Price ÷ Wealth"

  defp text("fr", :tab_pti), do: "BelCharts : Prix ÷ Revenu"
  defp text("nl", :tab_pti), do: "BelCharts: Prijs ÷ Inkomen"
  defp text(_, :tab_pti), do: "BelCharts: Price ÷ Income"

  defp text("fr", :tab_opt), do: "Sociétés d’opt. / 1 000 hab."
  defp text("nl", :tab_opt), do: "Optimalisatie-venn. / 1k"
  defp text(_, :tab_opt), do: "Tax-Opt Cos / 1k"

  defp text("fr", :tab_apb), do: "Taxe communale (IPP %)"
  defp text("nl", :tab_apb), do: "Gemeentebelasting (APB %)"
  defp text(_, :tab_apb), do: "Municipal Tax (APB %)"

  defp text("fr", :tab_bud), do: "Budget communal (€/hab.)"
  defp text("nl", :tab_bud), do: "Gemeentebudget (€/inw.)"
  defp text(_, :tab_bud), do: "Commune Budget (€/cap)"

  defp text("fr", :noscript_msg),
    do:
      "Activez JavaScript pour explorer la carte interactive des 565 communes. Les constats et tableaux complets figurent ci-dessous."

  defp text("nl", :noscript_msg),
    do:
      "Schakel JavaScript in om de interactieve kaart van 565 gemeenten te verkennen. Alle bevindingen en tabellen staan hieronder."

  defp text(_, :noscript_msg),
    do:
      "Enable JavaScript to explore the interactive 565-municipality map and scatter plots. All key findings and comparisons appear below."

  defp text("fr", :flip_heading),
    do: "Le grand basculement : le top 12 de BelCharts face au patrimoine"

  defp text("nl", :flip_heading),
    do: "De grote kanteling: de top 12 van BelCharts afgezet tegen vermogen"

  defp text(_, :flip_heading),
    do: "The great rank flip: BelCharts’ top 12 measured against wealth"

  defp text("fr", :flip_sub),
    do:
      "Gauche = rang #1 (le plus tendu) ; droite = rang #550 (le moins cher par rapport à l’assiette locale). Les enclaves patrimoniales chutent de 350 à 528 places ; le cœur de Bruxelles reste bloqué en tête."

  defp text("nl", :flip_sub),
    do:
      "Links = rang #1 (meest gespannen); rechts = rang #550 (goedkoopst t.o.v. lokaal vermogen). Vermogensenclaves zakken 350 tot 528 plaatsen; de Brusselse binnenring blijft bovenaan."

  defp text(_, :flip_sub),
    do:
      "Left = Rank #1 (most stretched); right = Rank #550 (cheapest relative to local wealth). Wealth enclaves plunge 350–528 places; inner Brussels stays pinned at #1–#10."

  defp text("fr", :flip_leg_inc), do: "Rang BelCharts (Prix ÷ Revenu imposable)"
  defp text("nl", :flip_leg_inc), do: "BelCharts-rang (Prijs ÷ Belastbaar inkomen)"
  defp text(_, :flip_leg_inc), do: "BelCharts rank (Price ÷ Taxable income)"

  defp text("fr", :flip_leg_opt), do: "Enclave patrimoniale (chute face au patrimoine)"
  defp text("nl", :flip_leg_opt), do: "Vermogensenclave (zakt t.o.v. vermogen)"
  defp text(_, :flip_leg_opt), do: "Wealth-backed enclave (drops against wealth)"

  defp text("fr", :flip_leg_bru), do: "Tension réelle face au patrimoine (reste dans le top 15)"
  defp text("nl", :flip_leg_bru), do: "Echt gespannen t.o.v. vermogen (blijft top 15)"
  defp text(_, :flip_leg_bru), do: "Genuinely stretched vs. wealth (stays top 15)"

  defp text("fr", :sec1_title),
    do: "1. Pourquoi le revenu imposable rate l’essentiel de la richesse"

  defp text("nl", :sec1_title),
    do: "1. Waarom belastbaar inkomen het grootste deel van het geld mist"

  defp text(_, :sec1_title), do: "1. Why taxable income misses where the money actually sits"

  defp text("fr", :sec1_p1),
    do:
      "Le revenu net imposable publié par Statbel ne voit que ce qui transite par la déclaration à l’impôt des personnes physiques (IPP). En Belgique, les ménages aisés contournent légalement ce dénominateur via plusieurs mécanismes clairement visibles dans d’autres registres officiels :"

  defp text("nl", :sec1_p1),
    do:
      "Het netto belastbaar inkomen van Statbel ziet alleen wat via de personenbelasting (PB) passeert. In België omzeilen hogere inkomens die noemer legaal via kanalen die rechtstreeks opduiken in andere officiële registers:"

  defp text(_, :sec1_p1),
    do:
      "Statbel’s net taxable income only sees earnings routed through personal income tax returns (IPP/PB). In Belgium, high earners legally bypass that denominator through mechanisms that leave a clear fingerprint across other official registers:"

  defp text("fr", :sec1_b1_head), do: "Sociétés de management et patrimoines :"

  defp text("fr", :sec1_b1_body),
    do:
      "rémunération de dirigeant minimale + dividendes VVPR-bis ou réserve de liquidation soumis au précompte mobilier libératoire (absents du revenu imposable IPP). Les sociétés de conseil en gestion (NACE 70.10/70.22) sont 7,6× plus denses dans le top 10 % immobilier (r = +0,75 en Belgique, +0,82 en Wallonie). Laethem-Saint-Martin culmine à 68,0 sociétés d’optimisation pour 1 000 habitants (80 % de mise en société), devant Schilde (42,7), Lasne (42,6) et Knokke-Heist (30,6)."

  defp text("nl", :sec1_b1_head), do: "Management- en patrimoniumvennootschappen:"

  defp text("nl", :sec1_b1_body),
    do:
      "een minimum bedrijfsleidersloon aangevuld met VVPR-bis-dividenden of liquidatiereserves via bevrijdende roerende voorheffing (onzichtbaar in het belastbaar inkomen). Adviesbureaus voor bedrijfsbeheer (NACE 70.10/70.22) zijn 7,6× dichter gezaaid in de duurste 10% gemeenten (r = +0,75 nationaal, +0,82 in Wallonië). Sint-Martens-Latem spant de kroon met 68,0 optimalisatievennootschappen per 1.000 inwoners (80% vennootschapsgraad), gevolgd door Schilde (42,7), Lasne (42,6) en Knokke-Heist (30,6)."

  defp text(_, :sec1_b1_head), do: "Management & patrimonium companies:"

  defp text(_, :sec1_b1_body),
    do:
      "a minimum director salary paired with VVPR-bis dividends or liquidation reserves taxed via liberating withholding tax (never appearing in personal taxable income). Management consultancy & head-office companies (NACE 70.10/70.22) are 7.6× denser in the priciest 10% of municipalities (r = +0.75 nationwide, +0.82 in Wallonia). Sint-Martens-Latem tops Belgium at 68.0 management/holding/real-estate companies per 1,000 residents (80% corporate incorporation rate), ahead of Schilde (42.7), Lasne (42.6), and Knokke-Heist (30.6)."

  defp text("fr", :sec1_b2_head), do: "Revenus immobiliers et capitaux :"

  defp text("fr", :sec1_b2_body),
    do:
      "les revenus nets immobiliers déclarés (résidences secondaires et biens locatifs, l’habitation propre étant exonérée) sont 3,0× plus élevés dans le décile le plus cher (r = +0,82 en Flandre, +0,84 en Wallonie), et les revenus taxés distinctement 2,4× plus élevés. Le revenu médian imposable n’explique à lui seul que 21 % de la variance des prix."

  defp text("nl", :sec1_b2_head), do: "Tweede verblijven en kapitaal:"

  defp text("nl", :sec1_b2_body),
    do:
      "aangegeven netto onroerende inkomsten (tweede verblijven en huurwoningen, aangezien de eigen woning vrijgesteld is) liggen 3,0× hoger in het duurste deciel (r = +0,82 in Vlaanderen, +0,84 in Wallonië), en afzonderlijk belaste inkomsten 2,4× hoger. Mediaan belastbaar inkomen alleen verklaart slechts 21% van de prijsverschillen."

  defp text(_, :sec1_b2_head), do: "Second homes & capital income:"

  defp text(_, :sec1_b2_body),
    do:
      "declared non-own-home real estate income (second homes and rental portfolios, since your primary home is exempt) is 3.0× higher in the priciest decile (r = +0.82 in Flanders, +0.84 in Wallonia), and separately taxed income is 2.4× higher. Median taxable income alone explains just 21% of house-price variance."

  defp text("fr", :sec1_b3_head), do: "Le contre-exemple d’Attert :"

  defp text("fr", :sec1_b3_body),
    do:
      "à la frontière luxembourgeoise, Attert affiche le revenu médian imposable n° 1 de Belgique (45 513 €) et le revenu disponible n° 1 (45 790 €), mais une maison médiane à 300 000 € (6,6×) et seulement 2,1 sociétés d’optimisation/1 000 hab. Knokke-Heist déclare 13 345 € de moins en revenu médian (32 168 €), mais ses maisons atteignent 815 000 € (25,3×)."

  defp text("nl", :sec1_b3_head), do: "Het tegenvoorbeeld van Attert:"

  defp text("nl", :sec1_b3_body),
    do:
      "aan de Luxemburgse grens heeft Attert het hoogste mediaan belastbaar inkomen van België (€ 45.513) en het hoogste beschikbaar inkomen (€ 45.790), maar een mediane huizenprijs van € 300.000 (6,6×) en amper 2,1 optimalisatievennootschappen/1.000 inw. Knokke-Heist geeft € 13.345 minder mediaan inkomen aan (€ 32.168), maar de mediane woning kost er € 815.000 (25,3×)."

  defp text(_, :sec1_b3_head), do: "The Attert counter-example:"

  defp text(_, :sec1_b3_body),
    do:
      "on the Luxembourg border, Attert posts Belgium’s #1 median taxable income (€45,513) and #1 disposable income (€45,790), driven by salaried cross-border commuters — yet median houses cost €300,000 (6.6×) and it has just 2.1 tax-opt companies per 1,000 residents. Knokke-Heist reports €13,345 less in median income (€32,168), yet houses sell for €815,000 (25.3×)."

  defp text("fr", :scatter_heading),
    do: "Prix médian des maisons face au patrimoine, à l’optimisation fiscale et aux budgets"

  defp text("nl", :scatter_heading),
    do: "Mediane huizenprijs versus vermogen, fiscale optimalisatie en gemeentebudget"

  defp text(_, :scatter_heading),
    do: "Median house price vs. wealth, tax optimization, and commune budgets (550 communes)"

  defp text("fr", :scatter_sub),
    do: "Changez d’axe horizontal pour comparer le pouvoir explicatif de chaque indicateur."

  defp text("nl", :scatter_sub),
    do: "Wissel de horizontale as om de verklaringskracht van elke indicator te vergelijken."

  defp text(_, :scatter_sub),
    do: "Switch the X-axis to compare how well each indicator explains Belgian house prices."

  defp text("fr", :x_wi), do: "Indice de patrimoine"
  defp text("nl", :x_wi), do: "Vermogensindex"
  defp text(_, :x_wi), do: "Composite Wealth Index"

  defp text("fr", :x_opt), do: "Sociétés d’opt. / 1k"
  defp text("nl", :x_opt), do: "Optimalisatie-venn. / 1k"
  defp text(_, :x_opt), do: "Tax-Opt Cos / 1k"

  defp text("fr", :x_apb), do: "Taxe communale IPP %"
  defp text("nl", :x_apb), do: "Gemeentebelasting APB %"
  defp text(_, :x_apb), do: "Municipal Tax (APB %)"

  defp text("fr", :x_bud), do: "Budget communal €/hab."
  defp text("nl", :x_bud), do: "Gemeentebudget €/inw."
  defp text(_, :x_bud), do: "Commune Budget (€/cap)"

  defp text("fr", :x_inc), do: "BelCharts : Revenu médian"
  defp text("nl", :x_inc), do: "BelCharts: Mediaan inkomen"
  defp text(_, :x_inc), do: "BelCharts: Median Income"

  defp text("fr", :reg_fla), do: "Flandre (280)"
  defp text("nl", :reg_fla), do: "Vlaanderen (280)"
  defp text(_, :reg_fla), do: "Flanders (280)"

  defp text("fr", :reg_wal), do: "Wallonie (251)"
  defp text("nl", :reg_wal), do: "Wallonië (251)"
  defp text(_, :reg_wal), do: "Wallonia (251)"

  defp text("fr", :reg_bru), do: "Bruxelles (19)"
  defp text("nl", :reg_bru), do: "Brussel (19)"
  defp text(_, :reg_bru), do: "Brussels (19)"

  defp text("fr", :hover_hint), do: "Survolez un point pour le détail communal"
  defp text("nl", :hover_hint), do: "Beweeg over een punt voor de gemeentegegevens"
  defp text(_, :hover_hint), do: "Hover any dot for the full municipal profile"

  defp text("fr", :corr_heading),
    do: "Ce qui prédit réellement les prix immobiliers (corrélation de Pearson r, n = 550)"

  defp text("nl", :corr_heading),
    do: "Wat Belgische huizenprijzen echt verklaart (Pearson-correlatie r, n = 550)"

  defp text(_, :corr_heading),
    do: "What actually predicts Belgian house prices (Pearson r across 550 municipalities)"

  defp text("fr", :corr_sub),
    do:
      "Le patrimoine, les sociétés de management, l’asymétrie des revenus et les faibles taux communaux écrasent le revenu médian imposable."

  defp text("nl", :corr_sub),
    do:
      "Vermogen, managementvennootschappen, inkomensscheefheid en lage gemeentebelastingen overklassen het mediaan belastbaar inkomen."

  defp text(_, :corr_sub),
    do:
      "Wealth stock, corporate optimization vehicles, income skew, and low municipal tax rates dwarf median taxable income."

  defp text("fr", :r2_1), do: "Revenu médian imposable seul (dénominateur BelCharts)"
  defp text("nl", :r2_1), do: "Mediaan belastbaar inkomen alleen (BelCharts-noemer)"
  defp text(_, :r2_1), do: "Median taxable income alone (BelCharts denominator)"

  defp text("fr", :r2_2), do: "+ sociétés d’opt., taux IPP, asymétrie et revenus locatifs"
  defp text("nl", :r2_2), do: "+ optimalisatie-venn., APB-tarief, scheefheid & 2e verblijf"
  defp text(_, :r2_2), do: "+ tax-opt cos, APB rate, income skew & 2nd-home income"

  defp text("fr", :r2_3), do: "+ facteurs bruxellois (part d’appartements, étrangers, 0 €)"
  defp text("nl", :r2_3), do: "+ Brusselse factoren (aandeel appartementen, buitenlanders, € 0)"
  defp text(_, :r2_3), do: "+ Brussels controls (apartment share, foreign & zero-inc %)"

  defp text("fr", :sec2_title), do: "2. Taux communaux plus bas, budgets communaux plus gras"
  defp text("nl", :sec2_title), do: "2. Lagere gemeentebelastingen, vettere gemeentebudgetten"
  defp text(_, :sec2_title), do: "2. Lower municipal tax rates, fatter commune budgets"

  defp text("fr", :sec2_p1),
    do:
      "La concurrence fiscale interne renforce la fracture : les additionnels communaux à l’IPP (r = −0,61) et les centimes additionnels au précompte immobilier (hors Bruxelles, r = −0,67) sont négativement corrélés aux prix immobiliers. Les communes wallonnes moins aisées prélèvent 8,0 % à 8,8 % d’IPP, alors que Knokke-Heist affiche 0,0 %, Schilde 5,0 %, Laethem-Saint-Martin 5,5 %, Uccle 5,6 % et Lasne 5,8 % (Coxyde et La Panne étaient aussi à 0 % en 2024 avant de passer à 5,0 % en 2026)."

  defp text("nl", :sec2_p1),
    do:
      "Binnenlandse fiscale concurrentie versterkt het effect: zowel de aanvullende personenbelasting (APB, r = −0,61) als de opcentiemen op de onroerende voorheffing (excl. Brussel, r = −0,67) correleren negatief met huizenprijzen. Armere Waalse gemeenten heffen 8,0% tot 8,8% APB, terwijl Knokke-Heist op 0,0% staat, Schilde op 5,0%, Sint-Martens-Latem op 5,5%, Ukkel op 5,6% en Lasne op 5,8% (Koksijde en De Panne rekenden in 2024 eveneens 0% voor ze in 2026 5,0% invoerden)."

  defp text(_, :sec2_p1),
    do:
      "Domestic tax competition amplifies the pattern: both municipal income tax surcharges (APB %, r = −0.61) and property-tax opcentiemen (excluding Brussels, r = −0.67) correlate negatively with house prices. Poorer Walloon communes charge 8.0–8.8% APB, while Knokke-Heist charges 0.0%, Schilde 5.0%, Sint-Martens-Latem 5.5%, Uccle 5.6%, and Lasne 5.8% (Koksijde and De Panne also charged 0% in 2024 before introducing 5.0% in 2026)."

  defp text("fr", :sec2_p2),
    do:
      "Malgré ces taux réduits, les communes chères engrangent des recettes fiscales propres nettement supérieures : en combinant l’IPP communal réel (Statbel 2024) et l’estimation du précompte immobilier communal via le cadastre, le décile le plus cher perçoit 1 048 €/habitant contre 603 €/habitant dans le décile le moins cher (r = +0,66). Knokke-Heist arrive n° 1 de Belgique avec 1 945 €/habitant sans impôt communal sur le revenu, grâce à un parc résidentiel estimé à 824 000 €/habitant."

  defp text("nl", :sec2_p2),
    do:
      "Ondanks die lagere tarieven innen dure gemeenten fors meer eigen belastinginkomsten: gecombineerd (reële gemeentelijke APB-opbrengst van Statbel 2024 plus geschatte gemeentelijke onroerende voorheffing op basis van het kadaster) haalt het duurste deciel € 1.048/inwoner op tegen € 603/inwoner in het goedkoopste deciel (r = +0,66). Knokke-Heist voert België aan met € 1.945/inwoner bij 0% personenbelasting, gedragen door een residentiële vastgoedvoorraad van naar schatting € 824.000/inwoner."

  defp text(_, :sec2_p2),
    do:
      "Despite charging lower rates, pricey communes still collect far larger budgets per resident: combining actual 2024 municipal APB collections with estimated municipal property-tax revenue from Statbel’s cadastral register, the priciest decile collects €1,048/capita versus €603/capita in the cheapest decile (r = +0.66). Knokke-Heist ranks #1 in Belgium at €1,945/capita with 0% income tax, funded off an estimated €824k/capita residential property stock."

  defp text("fr", :sec3_title),
    do: "3. Deux mondes opposés au sommet — et ce que cela change pour Bruxelles"

  defp text("nl", :sec3_title),
    do: "3. Twee tegengestelde werelden aan de top — en wat dat voor Brussel betekent"

  defp text(_, :sec3_title),
    do: "3. Two opposite worlds at the top — and why it splits Brussels"

  defp text("fr", :sec3_p1),
    do:
      "Les quatre communes suivies par brussels.wtf illustrent exactement cette ligne de fracture. Sur BelCharts, Uccle (21,8×) et Forest (23,2×) semblent aussi inaccessibles l’une que l’autre. Rapportées au patrimoine local, Uccle plonge au 463e rang belge (0,78× : riche base cadastrale, 20,7 sociétés d’opt./1 000 hab., IPP à 5,6 %), tandis que Forest grimpe au 2e rang national (1,59×). Ixelles (30,6×) cumule les deux effets : 50 % d’étrangers et 22,2 % de déclarations à revenu nul (fonctionnaires internationaux et étudiants), 64 % d’appartements et 24,9 sociétés d’opt./1 000 hab."

  defp text("nl", :sec3_p1),
    do:
      "De vier gemeenten die brussels.wtf opvolgt, tonen precies die breuklijn. Op BelCharts lijken Ukkel (21,8×) en Vorst (23,2×) bijna even onbetaalbaar. Afgezet tegen lokaal vermogen zakt Ukkel naar plaats #463 (0,78×: hoog kadastraal inkomen, 20,7 optimalisatievennootschappen/1.000 inw., 5,6% APB), terwijl Vorst stijgt naar #2 van heel België (1,59×). Elsene (30,6×) combineert beide werelden: 50% buitenlanders en 22,2% nul-aangiften (EU/NAVO-ambtenaren en studenten), 64% appartementen én 24,9 optimalisatievennootschappen/1.000 inw."

  defp text(_, :sec3_p1),
    do:
      "The four communes tracked by brussels.wtf sit right across this fault line. On BelCharts, Uccle (21.8×) and Forest (23.2×) look nearly identical. Measured against local wealth, Uccle drops to #463 in Belgium (0.78×: high cadastral wealth, 20.7 tax-opt companies/1k, 5.6% APB), while Forest rises to #2 nationwide (1.59×). Ixelles (30.6×) blends both dynamics: 50% foreign nationals and 22.2% zero-income tax returns (tax-exempt EU/NATO staff and students), 64% apartments, and 24.9 tax-opt companies/1k."

  defp text("fr", :th_group), do: "Profil"
  defp text("nl", :th_group), do: "Profiel"
  defp text(_, :th_group), do: "Group"

  defp text("fr", :th_communes), do: "Communes emblématiques"
  defp text("nl", :th_communes), do: "Typegemeenten"
  defp text(_, :th_communes), do: "Flagship communes"

  defp text("fr", :th_income_why), do: "Pourquoi BelCharts les place en tête"
  defp text("nl", :th_income_why), do: "Waarom ze op BelCharts bovenaan staan"
  defp text(_, :th_income_why), do: "Why BelCharts puts them at the top"

  defp text("fr", :th_wealth_shift), do: "Face au patrimoine local"
  defp text("nl", :th_wealth_shift), do: "Afgezet tegen lokaal vermogen"
  defp text(_, :th_wealth_shift), do: "Measured against local wealth"

  defp text("fr", :row_opt_group), do: "Enclaves patrimoniales et d’optimisation"
  defp text("nl", :row_opt_group), do: "Vermogens- en optimalisatie-enclaves"
  defp text(_, :row_opt_group), do: "Wealth & tax-optimization enclaves"

  defp text("fr", :row_opt_communes),
    do: "Knokke-Heist, Laethem-Saint-Martin, Lasne, Uccle, Woluwe-St-Pierre, Schilde"

  defp text("nl", :row_opt_communes),
    do: "Knokke-Heist, Sint-Martens-Latem, Lasne, Ukkel, Sint-Pieters-Woluwe, Schilde"

  defp text(_, :row_opt_communes),
    do: "Knokke-Heist, Sint-Martens-Latem, Lasne, Uccle, Woluwe-St-Pierre, Schilde"

  defp text("fr", :row_opt_why),
    do:
      "Revenu médian IPP masqué par les sociétés (21–68/1k), le patrimoine cadastral et les résidences secondaires ; IPP communal bas (0–5,8 %)."

  defp text("nl", :row_opt_why),
    do:
      "Mediaan PB-inkomen gedempt door vennootschappen (21–68/1k), kadastraal bezit en tweede verblijven; lage gemeentebelasting (0–5,8%)."

  defp text(_, :row_opt_why),
    do:
      "Masked median taxable income + heavy corporate optimization (21–68/1k), cadastral and 2nd-home wealth + low APB (0–5.8%)."

  defp text("fr", :row_opt_shift),
    do:
      "Chutent de 350 à 528 places (Lasne #12→#540, Laethem #10→#494, Uccle #7→#463, Knokke #2→#454)."

  defp text("nl", :row_opt_shift),
    do:
      "Zakken 350 tot 528 plaatsen (Lasne #12→#540, Latem #10→#494, Ukkel #7→#463, Knokke #2→#454)."

  defp text(_, :row_opt_shift),
    do: "Plunge 350–528 places (Lasne #12→#540, Latem #10→#494, Uccle #7→#463, Knokke #2→#454)."

  defp text("fr", :row_bru_group), do: "Tension urbaine de la première couronne bruxelloise"
  defp text("nl", :row_bru_group), do: "Stedelijke druk in de Brusselse binnenring"
  defp text(_, :row_bru_group), do: "Inner Brussels urban squeeze"

  defp text("fr", :row_bru_communes),
    do: "Schaerbeek, Forest, Saint-Gilles, Etterbeek, Ganshoren, Jette, Molenbeek"

  defp text("nl", :row_bru_communes),
    do: "Schaarbeek, Vorst, Sint-Gillis, Etterbeek, Ganshoren, Jette, Molenbeek"

  defp text(_, :row_bru_communes),
    do: "Schaerbeek, Forest, Saint-Gilles, Etterbeek, Ganshoren, Jette, Molenbeek"

  defp text("fr", :row_bru_why),
    do:
      "Peu de sociétés d’opt. (3,0–8,6/1k), sauf Ixelles (24,9). 50–75 % d’appartements (maisons rares), 30–50 % d’étrangers / 13–22 % de revenus nuls, pauvreté urbaine."

  defp text("nl", :row_bru_why),
    do:
      "Weinig optimalisatie-venn. (3,0–8,6/1k), behalve Elsene (24,9). 50–75% appartementen (huizen zijn schaars), 30–50% buitenlanders / 13–22% nul-aangiften, stedelijke armoede."

  defp text(_, :row_bru_why),
    do:
      "Not management-company havens (3.0–8.6/1k), except Ixelles (24.9). 50–75% apartments (making houses scarce), 30–50% foreign / 13–22% zero-income returns, genuine urban poverty."

  defp text("fr", :row_bru_shift),
    do:
      "Restent bloquées en tête (#1 Schaerbeek, #2 Forest, #3 Saint-Gilles) même face au patrimoine."

  defp text("nl", :row_bru_shift),
    do:
      "Blijven bovenaan (#1 Schaarbeek, #2 Vorst, #3 Sint-Gillis) ook tegenover lokaal vermogen."

  defp text(_, :row_bru_shift),
    do:
      "Stay pinned at #1–#10 (#1 Schaerbeek, #2 Forest, #3 Saint-Gilles) even against local wealth."

  defp text("fr", :meth_title), do: "Méthodologie et sources ouvertes"
  defp text("nl", :meth_title), do: "Methodologie en open bronnen"
  defp text(_, :meth_title), do: "Methodology & primary sources"

  defp text("fr", :meth_p1),
    do:
      "La Belgique ne publiant pas de registre communal du patrimoine net des ménages, l’indice composite de patrimoine évite toute circularité avec les prix de vente 2024 en combinant quatre piliers administratifs indépendants de Statbel (log-standardisés, médiane belge = 100) : revenu cadastral résidentiel par habitant (cadastre 2025), revenu net immobilier hors habitation propre par déclaration (2024), revenu net mobilier déclaré par déclaration (2024), et densité de sociétés TVA de management, holdings et sociétés immobilières (NACE 70.10, 70.22, 64.20–64.99, 68.10–68.20 ; 2024). Les cellules masquées pour secret statistique dans deux petites communes sont exclues de la moyenne plutôt que traitées comme zéro."

  defp text("nl", :meth_p1),
    do:
      "Omdat België geen openbaar gemeentelijk vermogensregister publiceert, vermijdt de samengestelde vermogensindex circulariteit met de verkoopprijzen van 2024 door vier onafhankelijke Statbel-pijlers te combineren (log-gestandaardiseerd, Belgische mediaan = 100): residentieel kadastraal inkomen per inwoner (kadaster 2025), aangegeven netto onroerend inkomen buiten eigen woning per aangifte (2024), aangegeven netto roerend inkomen per aangifte (2024) en de dichtheid van btw-plichtige management-, holding- en vastgoedvennootschappen (NACE 70.10, 70.22, 64.20–64.99, 68.10–68.20; 2024). Wegens geheimhouding onderdrukte cellen in twee kleine gemeenten worden uit het gemiddelde gelaten in plaats van als nul geteld."

  defp text(_, :meth_p1),
    do:
      "Because neither Statbel nor the National Bank publishes a direct municipal net-worth register, the Composite Wealth Index avoids circularity with 2024 sale prices by combining four independent Statbel administrative pillars (log-standardized, Belgian median = 100): residential cadastral income per capita (2025 cadastral register), declared non-own-home real estate income per return (2024), declared movable-asset income per return (2024), and corporate VAT density in management, holding, and real-estate patrimonium NACE codes (70.10, 70.22, 64.20–64.99, 68.10–68.20; 2024). Privacy-suppressed cells in two small municipalities are omitted from pillar averages rather than treated as zero."

  defp text("fr", :meth_p2),
    do:
      "Une vérification indépendante utilisant la valeur estimée du parc résidentiel par habitant (parc de bâtiments Statbel 2026 pondéré par les prix médians 2024 par type de bien — maisons 2/3 façades, villas 4 façades et appartements) produit le même basculement : Knokke-Heist passe à 0,99× le patrimoine immobilier par habitant (#545/550), tandis que la première couronne bruxelloise reste à 2,7–3,4×. Le budget fiscal propre par habitant additionne l’IPP communal effectivement perçu (Statbel 2024) et l’estimation du précompte immobilier communal (RC imposable × indexation 2,1763 × taux communal)."

  defp text("nl", :meth_p2),
    do:
      "Een onafhankelijke controle met de geschatte residentiële vastgoedwaarde per inwoner (Statbel-gebouwenpark 2026 gewogen met mediane verkoopprijzen 2024 per woningtype — gesloten/halfopen, open bebouwing en appartementen) levert dezelfde kanteling op: Knokke-Heist zakt naar 0,99× het woningvermogen per inwoner (#545/550), terwijl de Brusselse binnenring op 2,7–3,4× blijft. Het eigen gemeentelijk belastingbudget per inwoner telt de effectief geïnde APB (Statbel 2024) op bij de geschatte gemeentelijke onroerende voorheffing (belastbaar KI × index 2,1763 × gemeentelijk tarief)."

  defp text(_, :meth_p2),
    do:
      "An independent cross-check using estimated residential real-estate wealth per capita (Statbel 2026 building stock weighted by 2024 type-specific median prices for terraced/semi-detached houses, detached villas, and apartments) produces the same directional flip: Knokke-Heist drops to 0.99× per-capita housing wealth (#545/550), while inner Brussels remains at 2.7–3.4×. Commune core tax budgets per capita sum actual 2024 municipal APB revenue (Statbel) plus estimated municipal property tax (taxable KI × 2.1763 indexation × municipal rate)."
end
