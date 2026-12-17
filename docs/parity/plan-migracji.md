# Age of New Worlds · plan dokończenia migracji

Stan z 17 grudnia 2026 r. Archiwum `../aonw` na `c6473641`, projekt docelowy na `c7d2321f`. Dokument opisuje punkt wyjścia. [Wyniki i zakres wdrożenia M0 i M1](start-m0-m1.md) uwzględniają późniejsze zmiany kodu.

**Pierwszy cel to grywalna partia od menu do pierwszej produkcji na każdej z pięciu map.** Przed zmianami testy zakładania miast przechodziły, choć scenariusze menu uruchamiały się bez jednostki zdolnej założyć miasto. Ten przypadek wyznacza metodę dalszej migracji. Każdą funkcję sprawdzamy od miejsca, w którym gracz ją uruchamia, aż po widoczny wynik, zapis i powtórkę.

- [Scenariusze migracji](scenariusze-migracji.md) obejmują reguły, 40 komend, działania bez komendy, tryby gry i platformy.
- [Porównanie interfejsu](porownanie-ui.md) pokazuje różnice na przykładach z obu projektów oraz opisuje zachowanie okien i mapy.

## 1. Co przyjmujemy za wzorzec

| Obszar | Punkt odniesienia | Decyzja |
|---|---|---|
| Mechanika gry | `../aonw/packages/aonw_core/lib`, inicjalizacja w `../aonw/lib/game` i archiwalnym serwerze | Odtworzyć obserwowalne zachowanie w Ruście. Zachować udokumentowane poprawki po sprawdzeniu wpływu na balans i zapisy. |
| Widok gry | `../aonw/lib/game/presentation`, `../aonw/lib/map/rendering` i [obrazy referencyjne](reference-catalog.md) | Przywrócić kompozycję, gęstość informacji, warstwy, grafiki, rozmiary, wyzwalacze i nawigację. Każdą zamierzoną różnicę zaznaczyć przy danym scenariuszu. |
| Opcje | [Obecny ekran ustawień](../../clients/aonw_flutter/lib/features/settings/presentation/settings_screen.dart) i [lista funkcji](settings-audit.md) | Zachować pełny ekran, zapis preferencji, reset i ulepszenia. Szybkie opcje w grze czytają i zmieniają ten sam model. |
| Ulepszenia klienta | Bezpośrednie wejścia w tryby, tło menu, dostępność, wyszukiwanie, inspekcja wymagań, wybór profilu AI, obsługa kontrolera | Proponuję je zachować. Przywrócić brakujące ścieżki archiwum, w tym narzędzia. Przy konflikcie poza opcjami punktem wyjścia jest wygląd i zachowanie archiwum. |
| Prywatność | Widok danych dla konkretnego gracza, także w hotseat i powtórce | Dawny panel korzystający z całego świata otrzymuje dziś tylko ujawnione dane. Nieznana wartość ma osobny stan. Zmiana gracza czyści poprzedni widok. |

Archiwalny klient jest w głównym `lib/`. Archiwalny `engine/` opisuje etap przejściowy. W nowym projekcie istnieje już właściwy podział na silnik, projekcję dla gracza, środowisko lokalne i serwerowe, SDK oraz Flutter/Flame. Zachować tę strukturę i [ADR 0008](../adr/0008-engine-ownership.md). Wcześniejszy [raport UI](ui-flutter-migration-verification.md) zakładał swobodniejszą adaptację wyglądu. Obecny cel wymaga dodatkowego porównania ekranów.

### Zakres sprawdzenia przed wdrożeniem

Porównałem źródła, definicje komend, zawartość map, scenariusze dostarczane z aplikacją, manifesty, wybrane obrazy, testy i dotychczasowe raporty. Wykonałem `make client-dependency-check client-boundary-test` z wynikiem pozytywnym. Te kontrole sprawdzają importy i granice warstw. Przepuszczają np. decyzję o wyglądzie zwróconą jako poprawny DTO. W środowisku analizy brakowało Fluttera, Darta i Cargo. Wnioski o działaniu wynikają z kodu. Nie wykonywałem partii, kompilacji, testów natywnych ani pomiarów wydajności.

| Co sprawdzono | Wynik | Co pozostaje do udowodnienia |
|---|---|---|
| Komendy | Wszystkie 39 konkretnych komend domenowych archiwum mają odpowiedniki wśród [40 wariantów Rust](../../engine/crates/aonw_engine/src/application/command.rs). Dodatkowa `CancelResearchSelection` była jedną z 28 intencji UI. | Dostępność z menu, wymagania, koszt, wynik, odrzucenie, zdarzenia i widoczność dla każdego gracza. |
| Katalogi | Zgodne identyfikatory 17 typów jednostek, 59 budynków, 54 technologii, 11 cudów, 19 ulepszeń, 2 projektów, 5 specjalizacji, 8 rodzajów artefaktów i 24 państw. | Kolejność odblokowań, parametry, wyjątki reguł, użycie przez AI i pojawianie się w zwykłej partii. |
| Mapy | 5 map, 2624 heksy. JSON jest zgodny po pominięciu starych pól pochodnych `terrains`, `displayTerrain`, `yieldTerrain`. Kopie Fluttera odpowiadają `content/maps`. | Odtworzyć pola z pomocą właściwego dekodera Rust w teście. Sprawdzić generowanie startu, rozgrywkę i trafianie kursorem na granicach. |
| Obrazy | Sprawdzone rewizje, rozmiary i SHA-256 wszystkich 84 PNG w pięciu manifestach archiwum. 81 różnych sum. Klient ma 207 PNG w katalogach `goldens`. | Identyczna scena w obu grach. Część obrazów klienta pokazuje sam komponent. |
| Testy reguł | W [44 przykładach](../../engine/fixtures/canonical_commands/) jest 37 ruchów, 3 fortyfikacje, 2 anulowania i 2 pominięcia. Są też osobne testy podsystemów i [zgodności lokalnej z serwerem](../../engine/crates/aonw_server_runtime/tests/player_command_parity.rs). | Lokalny i serwerowy Rust mogą powtórzyć ten sam błąd. Potrzebne są niezależne wyniki z archiwum. |

## 2. Najpilniejsze problemy

### Start zwykłej gry

W [katalogu klienta](../../clients/aonw_flutter/lib/features/local_game/application/local_game_catalog.dart) pięć pozycji wskazuje na [scenariusze](../../clients/aonw_flutter/assets/scenarios/). Łącznie 16 miejsc startowych i 16 dowódców, zero osadników. Osobny plik `aonw2_starter.json` służy do podglądu i nie wchodzi do tej liczby.

1. [Ładowanie lokalne](../../clients/aonw_flutter/lib/features/map/infrastructure/engine_game_session_loader.dart) i [tworzenie meczu online](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/multiplayer_match_document_source.dart) używają tych plików.
2. [Bootstrap](../../engine/crates/aonw_content/src/scenario/bootstrap.rs) tworzy wyłącznie opisane jednostki. [Konstruktor jednostki](../../engine/crates/aonw_domain/src/unit/entity.rs) ustawia pustą armię. [Stan początkowy](../../engine/crates/aonw_domain/src/game_state/mod.rs) ma puste miasta i artefakty. [Start meczu](../../engine/crates/aonw_engine/src/match_start.rs) dodaje uczestników, cykl tur, mgłę i kontakty.
3. [Reguła zakładania miasta](../../engine/crates/aonw_engine/src/city/rules/founding.rs) dopuszcza osadnika albo dowódcę z oddziałem osadników. Dla pustej armii zwraca `CityFounderNoSettlers`. Bez miasta nie można wyprodukować osadnika. Na starcie nie ma też przedmiotów do zebrania na zwycięstwo kulturowe.
4. [Test online](../../clients/aonw_flutter/test_live/multiplayer_gameplay_journey.dart) zmienia teren i dodaje osadników. [Test natywny miasta](../../clients/aonw_flutter/test/features/cities/infrastructure/native_city_smoke_test.dart) też dostarcza własną jednostkę. [Automatyzacja tury](../../clients/aonw_flutter/integration_test/support/native_turn_automation_probe.dart) oczekuje konkretnego dowódcy. Zachować testy izolowane i dodać przejście przez prawdziwe menu.

**Naprawa.** Wzorcem są `../aonw/lib/game/infrastructure/persistence/initial_game_snapshot_factory.dart`, `StartingUnits.unitsForPlayers`, `InitialResourceDistributionGenerator`, `WorldArtifactGenerator` i serwerowy `initial_multiplayer_snapshot_factory.dart`. Rozdzielić start standardowy i jawnie zdefiniowany scenariusz testowy lub autorski. Wspólna funkcja Rust przyjmuje mapę, reguły, rzeczywisty skład, ustawienia i ziarno losowania. Generuje po wojowniku i osadniku, rozkłada dodatkowe zasoby bez nadpisywania złóż i celów, następnie rozmieszcza osiągalne artefakty, ustala mgłę i kontakty. Sprawdza możliwość założenia miasta przez każdego gracza i wykonalność włączonych zwycięstw. Jeśli warunki są sprzeczne, zwraca przyczynę przy konfiguracji.

Zachować tożsamość bazowej mapy. Zapisać wersję generatora, ziarno i wynik generacji w stanie wymaganym do odtworzenia meczu. Serwer wybiera i utrwala ziarno gry sieciowej. Klient otrzymuje tylko dozwolony widok. Wczytanie istniejącej partii nigdy nie losuje świata ponownie.

### Pozostałe ryzyka blokujące wydanie

| Ryzyko z kodu | Skutek i pierwsza poprawka | Dowód odbioru |
|---|---|---|
| [Makefile](../../Makefile) przekazuje do wydania domyślny adres lokalny. [Instrukcja wydania](../../clients/aonw_flutter/docs/release.md) używa innych zmiennych. [Konfiguracja](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/server_connection_config.dart) odrzuca ten adres w trybie release już w [kompozycji](../../clients/aonw_flutter/lib/app/composition/app_composition.dart). | Ujednolicić adres HTTPS i numer kompilacji, odrzucić błędną konfigurację przed budową. Oddzielić start lokalny od dostępności usług online. | Instalacja i uruchomienie zbudowanej aplikacji, menu i lokalna partia offline, potem logowanie online. |
| [Brama sieciowa](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/serverpod_game_session_gateway.dart) domyślnie otwiera `MapAssetPaths.starter` także po reconnect. [Walidator](../../clients/aonw_flutter/lib/features/map/infrastructure/recipient_projection_validator.dart) słusznie odrzuca inny hash. | Wybrać mapę z katalogu na podstawie potwierdzonej tożsamości meczu. Współdzielić sposób dopasowania z [powtórką online](../../clients/aonw_flutter/lib/features/replay/presentation/replay_online_opening.dart). | Utworzenie, dołączenie, wznowienie i utrata połączenia na każdej mapie. Zły hash musi być odrzucony. |
| [Endpoint](../../server/lib/src/game/game_endpoint.dart) udostępnia obserwację lobby. Nie znalazłem analogicznej ścieżki aktualizacji bezczynnej mapy. | Najpierw test dwóch klientów, potem w razie potrzeby powiadomienie o rewizji dla odbiorcy i uporządkowana synchronizacja. | A bez klikania widzi zaakceptowaną akcję B i timeout. Duplikat ani luka nie powtarzają animacji. |
| [Magazyn powtórek](../../clients/aonw_flutter/lib/features/replay/infrastructure/atomic_local_replay_store.dart) używa nazwy scenariusza. [Lista zapisów](../../clients/aonw_flutter/lib/features/save_game/presentation/load_game_screen.dart) przypisuje nagranie pierwszemu pasującemu zapisowi. | Wprowadzić stabilne ID partii i slotu oraz powiązanie z rewizją i skrótem stanu. Niejednoznaczną starą powtórkę pokazać osobno. | Dwie partie na tej samej mapie, import trzeciej, odwrócenie kolejności, usunięcie jednego slotu, odzyskanie kopii. Każda powtórka ma właściwy przebieg. |

## 3. Granica Rust i Flutter

**Test architektury.** Dwa różne interfejsy mogą na tych samych danych wybrać inne okno, grafikę i kolejność podpowiedzi. Przy tym samym ciągu komend silnik musi zwrócić te same wyniki, rewizje, zdarzenia i widoczność. Otwarcie, minimalizacja i zamknięcie okna mogą wywołać zapytanie odczytowe. Nie mogą zmienić partii.

| Warstwa | Odpowiedzialność |
|---|---|
| Rust | Stan, reguły, generacja, legalność i dokładne przyczyny odmowy, wyceny, przewidywane skutki, AI, rozstrzygnięcia, mgła, dostęp do danych, zapis i weryfikacja powtórek. |
| Serverpod | Konta, uczestnictwo, uprawnienia, zegar, transakcje, dostawa zmian i odtwarzanie po rozłączeniu. Wywołuje reguły Rust. |
| SDK i infrastruktura Fluttera | Ścisłe kodowanie, walidacja wersji, typów i spójności, identyfikacja gracza i rewizji. Przekazują niezmienne modele widoku. |
| Flutter i Flame | Lokalny szkic akcji, zaznaczenie, fokus, kolejność i wygląd okien, skróty, tłumaczenia, sortowanie widoku, kamera, animacje, dźwięk i preferencje. Brak własnej symulacji i drugiego stanu świata. |

### Co zmienić w kontraktach

| Kolejność | Dzisiejsza decyzja | Po zmianie |
|---|---|---|
| A1 | [Rozkazy](../../engine/crates/aonw_engine/src/unit_action_options/orders.rs) wybierają jeden `activeOrder` według priorytetu paska. | Rust zwraca współistniejące zajęcia i dostępność konkretnych komend. Flutter wybiera dominujący przycisk, podpis, ikonę i plakietkę. |
| A2 | [Zapytanie o miasto](../../engine/crates/aonw_contracts/src/client/request/query.rs) otrzymuje tylko ID i rewizję. [Flutter](../../clients/aonw_flutter/lib/features/cities/application/city_workflow.dart) zmienia listę lokalnie na podstawie pierwszej odpowiedzi. | Zapytanie przyjmuje szkic i proponowaną zmianę. Rust oblicza spójny wynik, kandydatów i możliwość ukończenia. Flutter rysuje, anulowanie usuwa szkic. Tylko `FoundCity` rozpoczyna budowę. |
| A3 | [Zmiana panelu](../../clients/aonw_flutter/lib/features/map/presentation/widgets/map_hud_panels.dart) przy wymaganym wyborze badań może wywołać [komendę](../../engine/crates/aonw_engine/src/research/commands.rs) i podnieść rewizję. | Zamknąć lokalnie albo zminimalizować. Osobny jawny zamiar odwołania decyzji wysyła komendę tylko wtedy, gdy decyzja ma skutek w regułach. |
| A4 | [Koniec tury](../../engine/crates/aonw_engine/src/turn_availability.rs) jest polityką prezentacji inną niż warunki komendy. [Lista pracy](../../engine/crates/aonw_engine/src/pending_turn_actions/query.rs) ustala kolejność fokusu. | Rust udostępnia sprawdzenie `EndTurn` i `SubmitTurn`, fakty o zobowiązaniach, pełny zbiór pracy, klasyfikację i widoczny kontakt. Flutter zarządza kolejnością, przyciskiem, potwierdzeniem i automatyzacją. Filtr nigdy nie upoważnia do automatycznego końca tury. |
| A5 | [Styl miasta](../../engine/crates/aonw_projection/src/research/city_architecture.rs) i [kolumna atlasu ulepszenia](../../engine/crates/aonw_projection/src/infrastructure.rs) są ustalane w Rust. | Ujawnić własne odblokowane technologie lub dozwolone fakty o epoce. Flutter wybiera ilustrację, wagi i remisy dla stylu, poziom i kolumnę. Przy braku informacji używa neutralnej grafiki. Zweryfikować, czy obcy rozwój nie ujawnia się przez wcześniej odkryte pole. |
| A6 | [Priorytet zwycięstwa](../../engine/crates/aonw_engine/src/outcome/victory_progress/status.rs) ogranicza [cel](../../engine/crates/aonw_engine/src/outcome/victory_progress/guidance.rs). [Badania](../../engine/crates/aonw_engine/src/research/recommendation.rs) ograniczają rekomendacje do trzech. | Rust liczy postęp każdego dozwolonego warunku, dokładne progi, ETA i strategiczną ocenę. Flutter ustala widoczny cel, ostrzeżenia, liczbę kart, porządek sekcji i sortowanie lokalne. Zapytania o duże listy mają jawny limit transportowy. |

Zachować w silniku np. `canExcavateArtifact`, możliwość założenia miasta, wycenę pośpiechu, punktację strategii, prognozę salda oraz koszt drogi. Oddzielić je od kolejności prezentacji. Autorski `defaultZoom` jest sugestią startową zapisaną w danych mapy. Kamera i jej późniejsze zmiany należą do Fluttera.

### Pierwsza zmiana kontraktu A1

1. Wykorzystać istniejące [dane własnej jednostki](../../engine/crates/aonw_projection/src/unit.rs). W odpowiedzi na `unitActionOptions` dla danego gracza, jednostki i rewizji zwrócić brakujące fakty o aktywnościach i wyniki walidacji `UnitCancel`, `WorkerJobCancel` oraz `WorkerAssignmentCancel`. Nie duplikować całej projekcji.
2. Zastąpić wymóg jednego trybu w [DTO](../../engine/crates/aonw_contracts/src/client/response/unit_orders.rs) i [parserze SDK](../../packages/aonw_engine_client/lib/src/protocol_active_unit_order.dart). W kliencie przenieść priorytet do czystej funkcji w `features/unit_actions`. [Pasek](../../clients/aonw_flutter/lib/features/unit_actions/presentation/active_unit_order_toolbar.dart) ma dostać wybrany model przycisków. Wzorzec kolejności jest w archiwalnym `hud_selection_unit_mode_action_specs.dart`.
3. Przy zmianie wyboru unieważniać poprzednie wywołania. Kliknięcie wiąże odbiorcę, sesję, jednostkę, wersję danych i zapytanie. Wysyłka następuje raz po ponownym sprawdzeniu kontekstu. Zablokowane anulowanie pracy nie może uruchomić szerszego anulowania wszystkich rozkazów.
4. Rozszerzyć [test paska](../../clients/aonw_flutter/test/features/unit_actions/presentation/active_unit_order_toolbar_test.dart) o równoczesne aktywności, ruch w kolejce z pominięciem, leczenie, trasę kupca i zmianę jednostki w trakcie zapytania. Na tych samych danych zbudować dwie kolejności prezentacji. Obie mają tę samą listę legalnych poleceń, a samo przełączenie układu daje zero wywołań modyfikujących stan.

### Zgodność i kolejność wdrożenia

1. Opisać zmianę decyzji o prezentacji z [ADR 0014](../adr/0014-shared-gameplay-read-models.md) w nowym ADR. Uaktualnić [mapę odpowiedzialności](ui-authority-map.md), która opisuje starsze API. Punkt wyjścia to Client API 47, Server Host API 11, zachowanie silnika 5 i zapis 3 z odczytem 2 dla zgodnego zachowania.
2. Zacząć od zapytań A1 i A2. Dla każdego wydawanego kontraktu razem zmienić DTO Rust, kodowanie lokalne i serwerowe, ścisły parser SDK, adaptery i testy. Sprawdzić odpowiedzi zapamiętane przez serwer. Nieznaną wersję odrzucić przed grą. Przy zmianie publicznego formatu uzgodnić wersje i kolejność wdrożenia klientów oraz hosta.
3. Przed zmianą projekcji zabezpieczyć historyczne zapisy, powtórki i odpowiedzi serwera. [Hash wyniku](../../engine/crates/aonw_local_runtime/src/client_protocol/mod.rs) obejmuje serializację wyniku z aktualizacją widoku. [Wpis powtórki](../../engine/crates/aonw_local_runtime/src/persistence.rs) przechowuje ten hash. Nawet przy tym samym świecie zmiana pól może unieważnić odtwarzanie. Wersjonować sposób weryfikacji i zachować odczyt poprzedniego wariantu lub jawnie oznaczyć niezgodność. Nigdy nie pomijać weryfikacji.
4. Przejrzeć osobno każdy wariant [InteractionStateDto](../../engine/crates/aonw_contracts/src/canonical/interaction.rs) i jego użycie w skrócie stanu. Szkic celowania może być lokalny. Odwracalne pominięcie przywraca ruch, a praca robotnika zmienia stan. Zachować skutki domenowe i czytnik starych danych. Zmiany reguł, np. limitu zaopatrzenia, ocenić osobno pod kątem wersji zachowania.
5. Przed publikacją przetestować powrót do poprzedniego zestawu binariów i danych na kopii. Skrypty [Godota](../../clients/aonw_godot/game/infrastructure/engine/client_protocol.gd) deklarują API 7. Odnotować istniejący rozjazd, oddzielić dostosowanie tego klienta od prac nad Flutterem.

## 4. Kolejność realizacji

| Etap | Zakres małych zmian | Kiedy można przejść dalej |
|---|---|---|
| M0 · punkt odniesienia | Uruchomić obie wersje na przypiętych rewizjach. Zabezpieczyć próbki zapisów, powtórek, odpowiedzi i obrazów. Dodać testy odtwarzające problemy z rozdziału 2 i test utrzymania opcji. | Każdy przypadek ma stan wejściowy, oczekiwany wynik i konkretny dowód. Błędy dają się powtórzyć albo zostają opisane jako niepotwierdzone. |
| M1 · grywalny początek | Wspólny start Rust, skład, tempo i artefakty. Równolegle poprawić konfigurację wydania i dobór mapy online. | Każdy gracz ma ścieżkę do pierwszego miasta. Człowiek i AI rozwijają osadę. Powtórzenie partii z tym samym ziarnem i rozkazami daje taki sam wynik. |
| M2 · rozkazy i miasto | A1–A3, potwierdzenie zmiany produkcji, korekta zaopatrzenia, etykieta miasta, powrót do menu. | Z menu przez miasto, badania, robotnika, produkcję i zmianę tury do zapisu. Brak komend przy nawigacji. |
| M3 · tura i HUD | Po zabezpieczeniu powtórek A4–A6, wspólne okna, panel celów rozwoju, jednostki i wszystkie kontrolki HUD. | Zmiana sposobu prezentacji nie wpływa na stan, weryfikację powtórki ani wynik meczu. Kontrola obrazu i wejścia dla każdego okna. |
| M4 · pełna partia | Domknąć walkę, logistykę, handel, AI, osiągnięcie każdej ścieżki zwycięstwa, oprawę i wydajność. | Partie od startu do wyniku i testy różnicowe według [scenariuszy](scenariusze-migracji.md). |
| M5 · ciągłość i sieć | Prace nad slotami, migracją danych, aktualizacjami pasywnymi i kontami rozpocząć już w M0. Tu zakończyć wspólny odbiór. | Testy na dwóch klientach, utrata sieci, hotseat, import i odtworzenie z kopii bez utraty danych i wycieków. |
| M6 · narzędzia i wydania | Edytory, własne mapy, pozostałe platformy i dystrybucja. Wykonalność mobilnego Rust i Web sprawdzić wcześniej, równolegle z M1. | Oddzielny dowód instalacji, wejścia, zapisu, ponownego uruchomienia, rozgrywki i wydajności dla każdej platformy. |

**Pierwsze trzy zmiany do przygotowania osobno.** Najpierw test pięciu rzeczywistych scenariuszy i próbki zgodności. Następnie standardowy start w Rust wraz z testem grywalności. Trzecia zmiana obejmuje A1, po niej A2 z odtworzeniem okna zakładania miasta. Nie łączyć zmiany wyglądu z korektą balansu w jednym przeglądzie.

## 5. Kiedy migracja jest zakończona

- Dla każdej pozycji macierzy istnieje wynik w archiwum i nowej grze, test lub nagranie oraz uzasadnienie świadomej różnicy. Nie przyjmować procentu gotowości na podstawie liczby plików ani testów.
- Scenariusze na wspólnych danych porównują legalność, koszty, kolejność zdarzeń, skutki, ruch, widoczność i wynik. Porównywać znaczenie danych po normalizacji formatów. Zgodność bajtów i skrótów sprawdzać w ramach tego samego kontraktu. Oczekiwań nie generuje testowany silnik.
- Wykonać `make bootstrap`, `make architecture-check`, `make engine-quality-check`, `make flutter-client-check`, `make server-native-test`, `make server-test` oraz `make generated-code-check`. Przypięte wersje to Flutter 3.44.2 i Rust 1.97.1.
- Osobno uruchomić `make server-integration-test`, `bash tool/run_server_integration.sh public-client` i testy produkcyjnych klientów. Dla wydań wykonać `make release-check` oraz uruchomić gotowy pakiet. [Lista testów integracyjnych](../critical-e2e.md) i [polityka zapisów](../engine-persistence.md) opisują istniejące narzędzia.
- W trybie profilowania sprawdzić `make flutter-client-full-hud-performance-check` oraz prawdziwą Dravonię. Dla obecnego testu macOS zachować p99 budowy klatki i rasteryzacji po 16,667 ms, zero przekroczeń i przyrost pamięci rezydentnej do 192 MiB. Pozostałe urządzenia wymagają własnych pomiarów.
