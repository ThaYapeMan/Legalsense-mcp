# LegalSense MCP-server (alleen lezen)

Met deze koppeling kunnen AI-assistenten, zoals Microsoft Copilot, gegevens opzoeken in **LegalSense Online** (API v3): clients, dossiers, contacten en hoe die met elkaar samenhangen. Je stelt je vraag in gewone taal, bijvoorbeeld:

- "Welke klanten zijn echt nieuw in 2026? Sla mediation-dossiers over."
- "Sinds wanneer is Jan de Vries klant bij ons?"
- "Geef alle contactpersonen met e-mailadres van client C1234."
- "Welke dossiers lopen er voor Bakkerij Jansen?"

**Iedereen werkt met zijn eigen LegalSense-account.** De assistent ziet dus precies wat jij in LegalSense mag zien. De koppeling vraagt gegevens alleen op en kan in LegalSense niets aanmaken, wijzigen of verwijderen.

Versie 0.7.0, geleverd door Active CRM. Dit is geen officieel product van LegalSense.

---

## 1. Hoe inloggen bij LegalSense werkt

Volgens de API-documentatie van LegalSense heeft de koppeling twee dingen nodig:

1. **API-client** (identifier + token). Hiermee herkent LegalSense de koppeling, maar deze sleutels geven zelf **geen** toegang tot gegevens. Je vraagt ze één keer aan bij LegalSense support (support@legalsense.nl). Ze zijn voor alle gebruikers hetzelfde.
2. **Een LegalSense-gebruikersaccount**: gebruikersnaam, wachtwoord en eventueel een 2FA-code. Met dit account logt de koppeling in. LegalSense geeft dan een sessiesleutel terug, die geldig blijft tot je uitlogt. Alles wat je opvraagt, valt onder de rechten van dit account.

| Gebruik | Welk LegalSense-account |
|---|---|
| Desktop-app op je eigen computer | Je eigen account, ingevuld in de extensie |
| Copilot of gehoste server, per gebruiker (aanbevolen) | Elke medewerker koppelt eenmalig zijn eigen account via een koppelpagina |
| Gehoste server, gedeeld | Eén serviceaccount voor iedereen (alleen als het echt nodig is) |

> **Testen voordat je ermee gaat werken:** de documentatie zegt dat je bij de gegevens komt via een account op die installatie. Er staat niet letterlijk dat afgeschermde dossiers (toegangstype, chinese wall) via de API verborgen blijven. Test dat met twee accounts die verschillende rechten hebben, voordat je erop vertrouwt.

## 2. Desktop-app

1. Download `legalsense-mcp-0.7.0.mcpb` en dubbelklik erop, of sleep het naar **Instellingen → Extensies**. Klik op **Installeren**.
2. Vul in:
   - **LegalSense-omgeving**: het eerste deel van je LegalSense-adres, bijv. `ambit` voor `https://ambit.legalsense.nl`
   - **API client identifier** en **API client token** (krijg je van de beheerder)
   - **Jouw LegalSense-gebruikersnaam** en **wachtwoord**
   - **2FA-geheim**: alleen als je account tweestapsverificatie heeft (zie hieronder)
3. Zet de extensie aan, start een nieuw gesprek en vraag: *"Test de LegalSense-verbinding."* Je ziet dan als welke LegalSense-gebruiker je bent ingelogd.

De desktop-app bewaart je wachtwoord en geheimen versleuteld in Windows Credential Manager of de macOS-sleutelhanger. Als de app de koppeling afsluit, logt de server automatisch uit bij LegalSense.

**2FA.** De koppeling logt bij elke start opnieuw in en heeft daarvoor een 2FA-code nodig. Die kan hij zelf maken met het geheim van je authenticator-app: de base32-tekst die je naast de QR-code zag toen je 2FA instelde. Heb je dat geheim niet meer, stel 2FA in LegalSense dan opnieuw in of vraag een beheerder om hulp. Bewaar het geheim alleen op je eigen computer.

**Als plugin (nieuwere versie van de desktop-app zonder Extensies-scherm).** De plugin vraagt zelf geen instellingen; die zet je eenmalig met een instelscript.

1. Installeer [Node.js](https://nodejs.org) (LTS). Controleer in een opdrachtprompt met `node -v`.
2. Pak `LegalSense-instellen.zip` uit en dubbelklik op `LegalSense-instellen.cmd`. Vul in: omgeving (bijv. `ambit` voor `https://ambit.legalsense.nl`), API client identifier en token, gebruikersnaam, wachtwoord en eventueel het 2FA-geheim. Het script slaat dit op in `%USERPROFILE%\.legalsense\config.json`. Identifier, token, wachtwoord en 2FA-geheim worden versleuteld met Windows (DPAPI): alleen jouw Windows-account op deze computer kan ze lezen.
3. Ga in de app naar **Plugins → Add → Upload plugin** en kies `legalsense-plugin-0.7.0.zip` (niet uitpakken).
4. Sluit de app helemaal af (ook in het systeemvak), start opnieuw en vraag in een taak: *"Test de LegalSense-verbinding."* Lokale servers van plugins draaien alleen in taken, niet in een gewone chat.

Wil je iets wijzigen, draai het instelscript dan opnieuw. Op macOS of Linux kun je het bestand `~/.legalsense/config.json` zelf maken met dezelfde veldnamen zonder `_dpapi` (bijv. `"password": "..."`); zet de rechten dan op 600. Instellingen via omgevingsvariabelen gaan altijd voor het bestand.

**Handmatig (andere MCP-client).** Hiervoor heb je Node.js 18 of nieuwer nodig. Zet dit in de MCP-configuratie van je client:

```json
{
  "mcpServers": {
    "legalsense": {
      "command": "node",
      "args": ["/pad/naar/index.js"],
      "env": {
        "LEGALSENSE_SUBDOMAIN": "ambit",
        "LEGALSENSE_CLIENT_IDENTIFIER": "<identifier>",
        "LEGALSENSE_CLIENT_TOKEN": "<token>",
        "LEGALSENSE_USERNAME": "<gebruikersnaam>",
        "LEGALSENSE_PASSWORD": "<wachtwoord>"
      }
    }
  }
}
```

In plaats van gebruikersnaam en wachtwoord kun je ook een bestaande sessiesleutel opgeven met `LEGALSENSE_AUTH_TOKEN`.

## 3. Microsoft Copilot (Copilot Studio)

Copilot Studio werkt alleen met MCP-servers die online draaien (transport "Streamable HTTP"). Daarom draait de server hier als webdienst, en meldt een medewerker zich twee keer aan:

1. **Microsoft Entra ID** bepaalt wie je bent. Alleen medewerkers die je in Entra toewijst, kunnen erbij.
2. **LegalSense**: elke medewerker koppelt eenmalig zijn eigen LegalSense-account. Daarna draait elke vraag met de LegalSense-rechten van die medewerker.

**Zo koppelt een medewerker zijn account:**
1. Bij de eerste vraag laat Copilot een aanmeldkaart zien. De medewerker meldt zich aan met zijn Microsoft-account.
2. Is het LegalSense-account nog niet gekoppeld, dan zegt de koppeling dat. De medewerker vraagt om de koppellink en krijgt een persoonlijke link die 10 minuten geldig is.
3. De medewerker opent de link in de browser en logt in met zijn LegalSense-gebruikersnaam, wachtwoord en eventueel 2FA-code.
4. De server logt in bij LegalSense en bewaart **alleen de sessiesleutel**, versleuteld (AES-256-GCM) en gekoppeld aan deze medewerker. Het wachtwoord wordt niet opgeslagen en komt nooit in de chat.
5. Klaar.

Ontkoppelen kan met "ontkoppel mijn LegalSense-account": de server logt dan uit bij LegalSense en wist de sleutel. Wordt de sessie in LegalSense beëindigd, bijvoorbeeld door een nieuw wachtwoord, dan vraagt de koppeling vanzelf om opnieuw te koppelen.

De koppellink is ondertekend en werkt maar één keer. Er zijn maximaal 5 inlogpogingen per link, en de link werkt alleen voor de medewerker die hem heeft aangevraagd.

### 3a. Server hosten

Draai de server op een **HTTPS-adres**, bij voorkeur Azure Container Apps in West-Europa, in de eigen Azure-omgeving van het kantoor. De map `azure/` bevat een `Dockerfile`, `package.json` (met de PostgreSQL-driver) en `schema.sql`. De container werkt standaard met Entra, een eigen LegalSense-account per gebruiker en de PostgreSQL-cache:

```
# vanuit de hoofdmap van de uitgepakte zip
docker build -f azure/Dockerfile -t legalsense-mcp:0.7.0 .
```

Koppel ook hier blijvende opslag aan `/data` voor de sessiesleutels (Azure Files).

**Cache in PostgreSQL (Azure Database for PostgreSQL Flexible Server).**
1. Maak een Flexible Server (bijv. Burstable B1ms) in dezelfde regio, met alleen privé-toegang (VNet-integratie of private endpoint) en TLS verplicht.
2. Draai `azure/schema.sql` als beheerder. Dat maakt de tabel `ls_cache` met row-level security en de rol `legalsense_app` (zonder BYPASSRLS).
3. Maak een cachesleutel: `openssl rand -hex 32`. Zet die, net als `LEGALSENSE_TOKEN_KEY`, `LEGALSENSE_CLIENT_TOKEN` en het databasewachtwoord, in **Azure Key Vault** en koppel ze als secrets aan de container.
4. Zet `DATABASE_URL=postgres://legalsense_app:<wachtwoord>@<server>.postgres.database.azure.com:5432/postgres?sslmode=require` en `LEGALSENSE_CACHE_PG_INIT=false`.

Hoe de cache gescheiden blijft: elke vraag draait met het eigen LegalSense-account van de ingelogde medewerker, en wat dat oplevert wordt alleen onder die medewerker (Entra-id) bewaard. De database dwingt dat af met row-level security: een verbinding ziet alleen rijen van de gebruiker die de server per transactie instelt. De inhoud is bovendien versleuteld (AES-256-GCM) met de gebruiker als gebonden gegeven, dus ook een databasebeheerder zonder de sleutel uit Key Vault kan niets lezen. Bij ontkoppelen, opnieuw koppelen of een verlopen LegalSense-sessie wordt de cache van die gebruiker gewist.

**Koppel blijvende opslag aan `/data`**, bijvoorbeeld een Azure Files-share. Daar staan de versleutelde sessiesleutels. Zonder blijvende opslag moet iedereen na een herstart opnieuw koppelen. Draai één exemplaar van de container, of laat alle exemplaren dezelfde share gebruiken.

| Variabele | Voorbeeld | Betekenis |
|---|---|---|
| `LEGALSENSE_SUBDOMAIN` | `ambit` | Eerste deel van het adres (`https://ambit.legalsense.nl`) |
| `LEGALSENSE_CLIENT_IDENTIFIER` | | API-client identifier |
| `LEGALSENSE_CLIENT_TOKEN` | | API-client token |
| `LEGALSENSE_TOKEN_KEY` | uitvoer van `openssl rand -hex 32` | Sleutel waarmee de sessiesleutels worden versleuteld. Bewaar hem als secret. Raak je hem kwijt, dan moet iedereen opnieuw koppelen. |
| `LEGALSENSE_TOKEN_STORE` | `/data/legalsense-tokens.json` | Bestand met de versleutelde sessiesleutels |
| `MCP_PUBLIC_URL` | `https://legalsense-mcp.example.com` | Openbaar adres zonder `/mcp`. Wordt ook gebruikt voor de koppellinks. |
| `MCP_AUTH` | `entra` | |
| `ENTRA_TENANT_ID` | | Directory (tenant) ID |
| `ENTRA_API_CLIENT_ID` | | Application (client) ID uit stap 3b |
| `ENTRA_REQUIRED_ROLES` | `LegalSense.User` | Optioneel, zie stap 3b.2 |
| `LEGALSENSE_USER_MODE` | `per-user` | `per-user` (standaard bij Entra) of `shared` |
| `LEGALSENSE_CACHE` | `postgres` | `postgres`, `memory` of `off`. Standaard `postgres` als `DATABASE_URL` of `PGHOST` is gezet. |
| `DATABASE_URL` | `postgres://legalsense_app:...@...:5432/postgres?sslmode=require` | Verbinding met de cachedatabase |
| `LEGALSENSE_CACHE_KEY` | uitvoer van `openssl rand -hex 32` | Sleutel voor de versleuteling van de cache (Key Vault). Kwijt = cache wordt opnieuw opgebouwd, verder geen gevolgen. |
| `LEGALSENSE_CACHE_PG_INIT` | `false` | `true` laat de server de tabel zelf aanmaken (alleen als de app-rol dat mag) |

De server is te bereiken op deze adressen:
- MCP: `https://<host>/mcp`
- Koppelpagina: `https://<host>/koppelen`
- Controle of de server draait: `/health`

Als er instellingen ontbreken, start de server niet.

### 3b. Microsoft Entra ID instellen

Copilot Studio gebruikt hiervoor **OAuth 2.0, type Manual**. *Dynamic discovery* en *Dynamic* werken niet, omdat Microsoft Entra ID geen automatische clientregistratie ondersteunt.

**1. App-registratie** (Entra-beheercentrum → *App-registraties → Nieuwe registratie*)
1. Naam `LegalSense MCP`, alleen accounts in deze organisatie (één tenant). Laat de omleidings-URI nog leeg.
2. Noteer de **Application (client) ID** en de **Directory (tenant) ID**.
3. Ga naar **Een API beschikbaar maken**. Zet de Application ID URI op `api://<client-id>` en voeg het bereik `LegalSense.Read` toe, met weergavenaam *LegalSense-gegevens lezen*.
4. Zet in het **Manifest** `requestedAccessTokenVersion` op `2`.
5. Maak onder **Certificaten en geheimen** een nieuw clientgeheim. Noteer de waarde en de vervaldatum.
6. Voeg onder **API-machtigingen** toe: je eigen API `LegalSense MCP` met gedelegeerde machtiging `LegalSense.Read`, en bij Microsoft Graph `openid`, `profile` en `offline_access`. Klik daarna op **Beheerderstoestemming verlenen**.

**2. Bepalen wie erbij mag (aanbevolen)**
1. Maak onder **App-rollen** een rol met waarde `LegalSense.User`, voor gebruikers en groepen.
2. Ga naar **Bedrijfstoepassingen** → `LegalSense MCP` → *Eigenschappen* en zet **Toewijzing vereist** op *Ja*.
3. Wijs onder *Gebruikers en groepen* de medewerkers of een groep toe aan deze rol.
4. Zet op de server `ENTRA_REQUIRED_ROLES=LegalSense.User`.

**3. Copilot Studio**
1. Open de agent en kies **Tools → Add a tool → New tool → Model Context Protocol**.
2. Vul de naam `LegalSense` in, een korte omschrijving en als **Server URL** `https://<host>/mcp`.
3. Kies **OAuth 2.0 → Manual** en vul in:
   - **Client ID** / **Client secret**: uit stap 1
   - **Authorization URL**: `https://login.microsoftonline.com/<tenant-id>/oauth2/v2.0/authorize`
   - **Token URL template** en **Refresh URL**: `https://login.microsoftonline.com/<tenant-id>/oauth2/v2.0/token`
   - **Scopes**: `api://<client-id>/LegalSense.Read offline_access`
4. Klik op **Create** en kopieer de **callback-URL**. Voeg die in de app-registratie toe onder **Verificatie → Platform toevoegen → Web**.
5. Ga terug naar Copilot Studio en kies **Next → Create new connection**. Meld je aan en kies **Add and configure**.

**Wat de server controleert.** Bij elk verzoek controleert de server het Entra-token:
- de handtekening;
- de uitgever: je eigen tenant;
- de doelgroep: deze API;
- de geldigheidsduur;
- de scope `LegalSense.Read`;
- eventueel de rol.

Tokens die niet namens een gebruiker zijn uitgegeven, maar alleen namens een app, worden geweigerd. Het Entra-token wordt nooit doorgestuurd naar LegalSense. Volgens de MCP-specificatie publiceert de server zijn gegevens op `/.well-known/oauth-protected-resource/mcp`.

**Auditlog.** Elke vraag en elke koppeling wordt als JSON-regel in de serverlog gezet, met tijdstip, Entra-gebruiker, naam, tool en zoekvraag. Wachtwoorden en tokens worden nooit gelogd.

### 3c. Alternatief: één gedeeld account

Zet `LEGALSENSE_USER_MODE=shared` en geef een serviceaccount op met `LEGALSENSE_USERNAME` en `LEGALSENSE_PASSWORD`, of met `LEGALSENSE_AUTH_TOKEN`. Iedereen ziet dan wat dat account mag zien.

Deze modus kun je beveiligen op twee manieren:
- met Entra: `MCP_AUTH=entra`;
- met een gedeelde sleutel: `MCP_AUTH=apikey` plus `MCP_API_KEY` van minstens 24 tekens. In Copilot Studio kies je dan *API key*, header `x-api-key`.

## 4. De tools

| Tool | Wat het doet |
|---|---|
| `ls_test_connection` | Test de verbinding en laat zien als welke LegalSense-gebruiker je bent ingelogd. |
| `ls_search_clients` | Clients zoeken op aanmaakdatum (`created_date`), het veld *Datum* (`date`), naam, nummer, tag of contact. |
| `ls_get_client` | Eén client met hoofdcontact, dossiers en andere clientrecords van hetzelfde contact. |
| `ls_search_matters` | Dossiers zoeken op client, tag (bijv. Mediation), datum, nummer of zoekterm. |
| `ls_search_contacts` | Contacten zoeken op naam, e-mail, telefoon, type of aanmaakdatum. |
| `ls_client_contact_persons` | Alle personen bij een client: hoofdcontact, contactpersonen en betrokkenen op dossiers. |
| `ls_get_contact` | Contact met gekoppelde personen en organisaties, clients en dossiers. |
| `ls_contact_client_since` | Vroegste datum waarop een contact bekend is, met onderbouwing. |
| `ls_check_new_clients` | Controleert per client of die echt nieuw is, met redenen. |
| `ls_new_clients_mailing` | Mailinglijst van echt nieuwe klanten (met contactpersonen), met per ontvanger NIEUW / CONTROLEREN / BESTAAND / DUBBEL / MEDIATION en de reden. Mediation-dossiers worden over alle jaren herkend op label, type dossier, praktijkgebied of "mediation" in de dossiernaam; cliënten en betrokkenen daarvan vallen af. Vergelijkt ook op e-mail, KvK en naam. In de desktop-app wordt ook een CSV-bestand gemaakt in `Documenten/LegalSense-MCP`. |
| `ls_time_summary` | Uren, gefactureerd honorarium (exclusief btw en kantoorkosten), aantal tijdregels en aantal verschillende medewerkers per dossier, medewerker, client of dossier+medewerker, met filters op periode, dossier, client, medewerker en "alleen actieve dossiers". Met `sort: "fees"` krijg je een ranglijst op omzet. De periode gaat over de datum van het werk, niet de factuurdatum. `billable_only` laat niet-declarabele en afgeboekte uren weg (nultarief blijft meetellen); `adjust_part_time` rekent uren en honorarium per medewerker om naar voltijd. Daarvoor moet de opmerking bij de targets in LegalSense met het percentage beginnen, bijvoorbeeld "80%". Telt in de server en stuurt alleen het resultaat terug. |
| `ls_api_get` | Vrije alleen-lezen query op elk API-endpoint (behalve inloggen en uitloggen). Met `fields` krijg je alleen de gekozen velden terug, met `count_only` alleen het aantal. |
| `ls_cache_status` | Welke cache er gebruikt wordt en per lijst het aantal regels en wanneer die is bijgewerkt. |
| `ls_refresh_cache` | Wist de cache van jou (geheugen en opslag). De volgende vraag haalt alles vers op. |
| `ls_link_account` | Alleen bij gebruik per gebruiker in Copilot of de gehoste server: geeft de persoonlijke koppellink. |
| `ls_unlink_account` | Alleen bij gebruik per gebruiker in Copilot of de gehoste server: logt uit bij LegalSense en wist de sleutel. |

### Hoe "echt nieuw" wordt bepaald

`ls_check_new_clients` markeert een client als **waarschijnlijk bestaande klant** als een van deze dingen klopt:
- het veld *Datum* ligt vóór de periode;
- het contact bestond al eerder;
- hetzelfde contact heeft een ouder clientrecord;
- een gekoppelde organisatie of persoon was al klant of bestond al;
- het contact is betrokkene in een ouder dossier;
- de client heeft een dossier met een datum vóór de periode.

Bij elke markering staat de reden. Het resultaat hangt af van je rechten: wie maar een deel van de clients mag zien, krijgt ook een beperkt overzicht.

## 5. Prestaties en privacy

- Sommige vragen kan de LegalSense API niet direct filteren, zoals "dossiers per client". De server werkt daarom met complete lijsten (clients, dossiers, contacten, tijdregels vanaf 1 januari vorig jaar, betrokkenen per dossier) en houdt die bij in een cache, per gebruiker apart.
- **Bijwerken:** na de eerste keer haalt de server alleen nog op wat sinds de vorige keer is gewijzigd (`modified_date`), hooguit eens per minuut. Daarnaast telt hij hoeveel regels LegalSense heeft; wijkt dat af (bijv. door een verwijderd record of andere rechten), dan laadt hij de lijst opnieuw. Na 24 uur volgt altijd een volledige herlaadbeurt; oudere gegevens worden nooit gebruikt.
- **Gefactureerde bedragen:** bij elke tijdregel bewaart de cache ook het gefactureerde bedrag en de factuur. Bij het bijwerken haalt de server ook de tijdregels op van facturen die sinds de vorige keer zijn gewijzigd, zodat nieuwe facturen en creditnota's meetellen. Zijn dat er meer dan 100, dan laadt hij de lijst opnieuw. Mag je account geen facturen zien, dan kunnen bedragen tot de volgende volledige herlaadbeurt achterlopen; het antwoord meldt dat.
- **Lokaal (desktop-app / plugin op Windows):** de cache staat in `%USERPROFILE%\.legalsense\cache`, versleuteld met AES-256-GCM. De sleutel staat in `cache.key.dpapi` en is beschermd met Windows DPAPI: alleen jouw Windows-account op deze computer kan hem gebruiken. Zonder Windows (macOS/Linux) blijft de cache in het geheugen en komt er niets op schijf.
- **Gehost (Azure):** cache in PostgreSQL, zie 3a.
- Pagina's worden parallel opgehaald (standaard 6 tegelijk, `LEGALSENSE_CONCURRENCY`).
- Instellingen: `LEGALSENSE_CACHE` (`encrypted-file`, `postgres`, `memory`, `off`), `LEGALSENSE_CACHE_SYNC_SECONDS` (60), `LEGALSENSE_CACHE_FULL_HOURS` (24), `LEGALSENSE_LOGLINES_SINCE` (1 januari vorig jaar), `LEGALSENSE_CACHE_DIR`.
- Cache wissen: vraag "wis de LegalSense-cache" (tool `ls_refresh_cache`), of verwijder de map `.legalsense\cache`.
- Gegevens gaan alleen naar jullie eigen LegalSense-omgeving en, als antwoord op een vraag, naar de AI-assistent die je gebruikt en dus naar de leverancier daarvan.
- In de gehoste variant staan op schijf alleen de versleutelde sessiesleutels; de cache staat versleuteld in PostgreSQL. Wachtwoorden worden nergens bewaard. De enige uitzondering is de desktop-app: daar staat je wachtwoord versleuteld in de instellingen op je eigen computer.

## 6. Problemen oplossen

| Melding | Oplossing |
|---|---|
| `Configuratie ontbreekt` | Vul de omgeving, de API-client identifier en het token in. |
| `Geen LegalSense-gebruikersaccount ingesteld` | Vul je gebruikersnaam en wachtwoord in bij de extensie. |
| `Inloggen bij LegalSense mislukt` | Gebruikersnaam, wachtwoord of 2FA-code klopt niet. Gebruik je 2FA in de desktop-app, controleer dan het 2FA-geheim. |
| `LegalSense 403` | De API-client identifier of het token klopt niet, of is niet actief voor deze omgeving. |
| `Je LegalSense-account is nog niet gekoppeld` | Vraag Copilot om de koppellink. |
| `LegalSense accepteert de aanmelding niet meer` | Je sessie is beëindigd, bijvoorbeeld door een nieuw wachtwoord. Koppel opnieuw. |
| `401 invalid_token ... 'aud'` | De scope in Copilot Studio wijst naar een andere app, of `ENTRA_API_CLIENT_ID` klopt niet. |
| `401 invalid_token ... 'iss'` | `ENTRA_TENANT_ID` klopt niet, of de tokenversie staat niet op 2 (stap 3b.1, punt 4). |
| `403 insufficient_scope` | De scope ontbreekt, of de gebruiker heeft de rol niet. |
| AADSTS50011 bij aanmelden | De callback-URL van Copilot Studio staat niet als Web-omleidings-URI in de app-registratie. |
| "Deze link werkt niet meer" | De koppellink is verlopen of al gebruikt. Vraag een nieuwe aan. |

## 7. Ontwikkelen

```
npm install
npm run typecheck
npm run build        # dist/index.js: één bestand, geen node_modules nodig
cp dist/index.js bundle/server/index.js && cp README.md bundle/
```
