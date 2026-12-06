defmodule BrusselsWtfWeb.HousingWealthNotePageTest do
  use BrusselsWtfWeb.ConnCase, async: true

  test "renders the standalone housing-wealth note in FR, NL and EN with SEO metadata", %{
    conn: conn
  } do
    expected = %{
      "fr" => "Ce que le ratio prix/revenu cache",
      "nl" => "Wat prijs-tot-inkomen verbergt",
      "en" => "What price-to-income hides"
    }

    for {locale, heading} <- expected do
      html =
        conn |> recycle() |> get("/notes/housing-wealth?lang=#{locale}") |> html_response(200)

      assert html =~ heading
      assert html =~ ~s(data-housing-wealth-app)
      assert html =~ ~s(data-locale="#{locale}")
      assert html =~ ~s(/data/belgium-housing-wealth-2024.json)

      expected_canonical = BrusselsWtfWeb.PublicUrl.localized("/notes/housing-wealth", locale)
      assert html =~ ~s(rel="canonical" href="#{expected_canonical}")

      assert html =~ ~s(hreflang="fr")
      assert html =~ ~s(hreflang="nl")
      assert html =~ ~s(hreflang="en")
    end
  end

  test "is linked from the footer without appearing in the primary council nav", %{conn: conn} do
    html = conn |> get("/about?lang=en") |> html_response(200)
    doc = LazyHTML.from_document(html)

    assert doc |> LazyHTML.query("footer a[href='/notes/housing-wealth?lang=en']") |> Enum.any?()

    refute doc
           |> LazyHTML.query("nav[data-site-nav] a[href*='/notes/housing-wealth']")
           |> Enum.any?()
  end

  test "serves the bundled 565-municipality JSON dataset", %{conn: conn} do
    body = conn |> get("/data/belgium-housing-wealth-2024.json") |> response(200)
    decoded = Jason.decode!(body)

    assert decoded["meta"]["municipalities"] == 565
    assert decoded["meta"]["ranked"] == 550
    assert length(decoded["records"]) == 565
  end
end
