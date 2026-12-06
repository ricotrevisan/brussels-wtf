defmodule BrusselsWtfWeb.PublicationComponents do
  use Phoenix.Component

  attr :locale, :string, required: true

  def footer(assigns) do
    ~H"""
    <footer class="site-footer">
      <div class="site-container grid gap-6 py-8 sm:grid-cols-[minmax(0,2fr)_minmax(0,1fr)]">
        <div>
          <img
            src="/images/brand/logo-horizontal-dark.svg"
            alt="brussels.wtf"
            width="180"
            height="43"
          />
          <p class="measure mt-2 text-sm leading-6">{copy(@locale, :promise)}</p>
        </div>
        <ul class="text-sm">
          <li>
            <a href={"/coverage?lang=#{@locale}"} class="inline-flex min-h-11 items-center underline">{copy(
              @locale,
              :coverage
            )}</a>
          </li>
          <li>
            <a href={"/about?lang=#{@locale}"} class="inline-flex min-h-11 items-center underline">{copy(
              @locale,
              :about
            )}</a>
          </li>
          <li>
            <a
              href={"/notes/housing-wealth?lang=#{@locale}"}
              class="inline-flex min-h-11 items-center underline"
            >{copy(@locale, :housing_wealth_note)}</a>
          </li>
        </ul>
      </div>
    </footer>
    """
  end

  attr :locale, :string, required: true
  attr :item_id, :string, required: true

  def correction_form(assigns) do
    ~H"""
    <details :if={BrusselsWtf.Suggestions.enabled?()} class="disclosure mt-3 text-sm">
      <summary>
        <span class="hero-flag-micro size-4" aria-hidden="true"></span>{copy(@locale, :correct)}
      </summary>
      <p class="mt-2">{copy(@locale, :private)}</p>
      <form
        method="post"
        action={"/items/#{@item_id}/suggestions/correction?lang=#{@locale}"}
        class="mt-3 space-y-3"
      >
        <input type="hidden" name="_csrf_token" value={Plug.CSRFProtection.get_csrf_token()} />
        <label class="block">
          {copy(@locale, :body)}
          <textarea
            name="body"
            required
            minlength="10"
            maxlength="10000"
            rows="4"
            class="textarea textarea-bordered mt-1 w-full"
          ></textarea>
        </label>
        <label class="block">
          {copy(@locale, :contact)}
          <input name="contact" maxlength="500" class="input input-bordered mt-1 w-full" />
        </label>
        <label class="sr-only" aria-hidden="true">Website<input
          name="website"
          tabindex="-1"
          autocomplete="off"
        /></label>
        <button class="btn btn-sm min-h-11" type="submit">{copy(@locale, :send)}</button>
      </form>
    </details>
    """
  end

  defp copy(locale, key) do
    %{
      "en" => %{
        promise:
          "Council agendas, votes and decisions from Ixelles, Uccle, Forest and the City of Brussels, in French, Dutch and English. Published items link to the official municipal document, and AI-written or machine-translated text is labelled.",
        coverage: "Coverage and source checks",
        about: "About and corrections",
        housing_wealth_note: "Note: Belgian housing, wealth & tax",
        correct: "Report an error in this item",
        private:
          "Your report goes privately to editorial review. It does not change the published page automatically. Contact details are optional and never published.",
        body: "What should we check? Include a source or page reference if possible.",
        contact: "Contact details (optional)",
        send: "Send private correction"
      },
      "fr" => %{
        promise:
          "Ordres du jour, votes et décisions des conseils d’Ixelles, Uccle, Forest et de la Ville de Bruxelles, en français, néerlandais et anglais. Les points publiés renvoient au document communal officiel, et les textes rédigés par IA ou traduits automatiquement sont signalés.",
        coverage: "Couverture et vérification des sources",
        about: "À propos et corrections",
        housing_wealth_note: "Note : immobilier, patrimoine et fiscalité",
        correct: "Signaler une erreur dans ce point",
        private:
          "Votre signalement est transmis à la rédaction en privé. Il ne modifie pas automatiquement la page publiée. Vos coordonnées sont facultatives et ne sont jamais publiées.",
        body: "Que devons-nous vérifier ? Indiquez si possible une source ou une page.",
        contact: "Coordonnées (facultatives)",
        send: "Envoyer la correction en privé"
      },
      "nl" => %{
        promise:
          "Agenda’s, stemmingen en besluiten van de gemeenteraden van Elsene, Ukkel, Vorst en de Stad Brussel, in het Frans, Nederlands en Engels. Gepubliceerde punten verwijzen naar het officiële gemeentelijke document, en door AI geschreven of machinaal vertaalde tekst wordt vermeld.",
        coverage: "Dekking en broncontroles",
        about: "Over de site en correcties",
        housing_wealth_note: "Notitie: wonen, vermogen en belastingen",
        correct: "Een fout in dit punt melden",
        private:
          "Uw melding gaat privé naar de redactie. Ze wijzigt de gepubliceerde pagina niet automatisch. Contactgegevens zijn optioneel en worden nooit gepubliceerd.",
        body: "Wat moeten we controleren? Vermeld indien mogelijk een bron of paginanummer.",
        contact: "Contactgegevens (optioneel)",
        send: "Privécorrectie versturen"
      }
    }[locale][key]
  end
end
