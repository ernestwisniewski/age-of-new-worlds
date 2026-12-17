# M0 i M1 · uruchomienie partii

Stan z 17 grudnia 2026 r. [Plan](plan-migracji.md) opisuje stan sprzed zmian. [Macierz odbioru](scenariusze-migracji.md) zawiera też kryteria dla dalszych etapów.

## Stan odniesienia

Archiwum pochodzi z rewizji `c6473641e57eb4337218234669c361db01c45d6e` w `../aonw`. W rewizji `c7d2321f344c15e434dc0de6635562d90887b668` projektu docelowego każdy z 16 graczy na pięciu mapach dostawał dowódcę z pustą armią. Żaden nie miał osadnika. [Kontrola zasobów](../../tool/test_start_assets.py) odtworzyła pięć błędów przed zmianą scenariuszy.

Wersja 1 zachowuje autorską listę jednostek i dotychczasowe skróty scenariuszy. Osobny scenariusz podglądu `aonw2_starter.json` pozostał w tym formacie. Dotychczasowe zapisy i powtórki zachowują zapisany stan, włącznie z dawnym rozmieszczeniem jednostek.

## Zasady nowego startu

Wersja 2 [scenariuszy aplikacji](../../clients/aonw_flutter/assets/scenarios/) wymaga dodatniego 32-bitowego `startSeed`. Współrzędne wojownika i osadnika określa autor mapy. [Walidacja](../../engine/crates/aonw_content/src/scenario/roster.rs) sprawdza skład, teren, sąsiedztwo, cele i minimalną odległość miast. [Wspólny start w Rust](../../engine/crates/aonw_content/src/scenario/bootstrap.rs) odrzuca obce identyfikatory, pomija wolne miejsca i dopiero potem tworzy dodatkowe złoża oraz osiem artefaktów. Oddzielny stan gospodarki zachowuje ziarno i rozmieszczenie złóż. Mapa bazowa zachowuje swój skrót.

| Mapa | Liczba graczy w Hotseat | Ziarno | Pozycje osadników w kolejności graczy (kolumna, wiersz) |
|---|---|---|---|
| Starter | 2 | 1001 | (2, 1), (4, 4) |
| Dravonia | 2–4 | 1002 | (10, 7), (30, 22), (30, 6), (10, 22) |
| Myranth | 2–3 | 1003 | (6, 4), (17, 14), (13, 5) |
| Terenos | 2–3 | 1004 | (5, 9), (15, 11), (14, 5) |
| Verdantia | 2–4 | 1005 | (7, 4), (19, 15), (22, 4), (11, 14) |

Flutter wybiera mapę i skład, pokazuje wybór tempa i odczytuje wyniki silnika. Domyślne tempo w Single to `normal90`, w Hotseat `unlimited`. Ustawienia interfejsu gracza pozostają po stronie klienta. Gra online odczytuje identyfikatory mapy i reguł z lobby, a przy synchronizacji porównuje skróty mapy i reguł, identyfikator meczu oraz gracza.

Silnik udostępnia dodatkowe złoża w `fog.discoveredResources` po odkryciu pola i wymaganej technologii. Zasoby uwzględnia w ocenie lokalizacji miasta, przychodach, stabilności i pracy robotników. Flutter dobiera ikony do zasobów aktualnego gracza, z zachowaniem ustawień widoczności. Zmiana gracza w Hotseat odświeża ikony. [Kontrakt](../multiplayer-protocol.md) wymaga zgodnych wersji bibliotek i klientów. API klienta ma numer 48, a natywnego hosta serwera 12. Schemat zapisu pozostaje w wersji 3.

## Jak odtworzyć sprawdzenia

| Polecenie z katalogu głównego | Zakres |
|---|---|
| `make bootstrap-start` | Instaluje Rust i Flutter z Dartem na Macu z Apple Silicon pod `.toolchains/`, sprawdza sumy pobranych plików i uruchamia `make test-start`. Nie zmienia profilu powłoki. |
| `make test-start` | Testy danych i bibliotek Rust, w tym gospodarki, protokołu Dart, startu, Hotseat, ustawień, widoczności złóż, sesji i powtórek Fluttera. |
| `make start-assets-test` | Porównanie kopii map, 16 par jednostek, 84 plików PNG z manifestami archiwum i walidacja parametrów wydania. Wymaga Pythona 3. |
| `make test-reference-start` | Uruchamia wybrane testy Dart i Flutter archiwum w tymczasowej kopii. Domyślną ścieżkę można zmienić przez `AONW_REFERENCE_REPO`. |
| `make rust-test` | Wszystkie testy Rust w przestrzeni roboczej. |
| `make flutter-client-check` | Cały zestaw Fluttera, w tym testy graficzne, kontrola map, formatowanie, analiza i granice warstw. |
| `make bootstrap generated-code-check` | Uruchamiane po instalacji SDK. Pobiera zależności i właściwą wersję Serverpod CLI. Sprawdza wyniki generatorów na tymczasowej kopii. |
| `make server-integration-test` | Testy integracyjne Serverpoda z PostgreSQL i pgvector. Wymagają działającego Dockera z Compose. |
| `make test-start-online` | Pobiera zależności i uruchamia SDK oraz Fluttera na lokalnym Serverpodzie i osobnym PostgreSQL. Obsługuje m.in. kontekst Dockera z OrbStack. |

## Dowody działania

- [Test rozgrywki](../../engine/crates/aonw_local_runtime/tests/packaged_start.rs) obejmuje wszystkie 31 obsługiwanych składów, w tym wolne miejsca między graczami. Po jednym składzie przypada na Starter, po cztery na Myranth i Terenos oraz po jedenaście na Dravonię i Verdantię. Cztery połączenia tempa, trybu i mgły dają 124 rozgrywki i 304 sprawdzone miejsca. Test obejmuje wszystkie początkowe miasta, ukończenie produkcji robotników, wznowienie i powtórkę.
- [Test wznowienia pracy robotnika](../../engine/crates/aonw_local_runtime/tests/packaged_start/worker_resume.rs) przedłuża pięć z tych rozgrywek. Na każdej mapie pierwszy gracz przy pełnym składzie, w trybie sekwencyjnym z mgłą i tempem `normal90`, bada rolnictwo i automatyzuje robotnika. Test zapisuje grę po rozpoczęciu prac i wznawia ją w drugim silniku. Porównuje stan oraz zdarzenia po każdej turze. Oba przebiegi kończą to samo ulepszenie raz, w tym samym miejscu i w tej samej turze.
- [Test AI](../../engine/crates/aonw_ai/tests/packaged_ai_start.rs) sprawdza 32 pozycje w dwóch trybach tur z mgłą. Każda AI zakłada własne miasto i wydaje zlecenie produkcji.
- [Test menu](../../clients/aonw_flutter/test/features/local_game/presentation/packaged_opening_test.dart) przechodzi przez wybór mapy, podsumowanie, wybór osadnika i terytorium oraz pierwszy rozkaz założenia miasta. Korzysta z Fluttera, Flame i natywnego Rust na każdej z pięciu map. [Test sesji](../../clients/aonw_flutter/test/features/local_game/infrastructure/local_game_catalog_smoke_test.dart) rozgrywa dwie rundy z AI i przywraca prywatną turę drugiego gracza po zapisie Hotseat.
- [Test złóż](../../engine/crates/aonw_engine/tests/economy/deposits.rs) sprawdza dochód, stabilność, wydobycie ropy po wynalezieniu silnika spalinowego i ochronę przed podwójnym naliczeniem zasobu. [Test widoku gracza](../../engine/crates/aonw_server_runtime/tests/submit_turn/standard_start.rs) sprawdza, czy odkrycie technologii przez jednego gracza zachowuje prywatność złoża.
- [Test serwera](../../engine/crates/aonw_server_runtime/tests/submit_turn/standard_start.rs) otwiera każdą mapę dla dwóch uczestników i sprawdza prywatność ich widoków. Nie obejmuje transportu WebSocket.
- [Test przerwania synchronizacji](../../clients/aonw_flutter/test/features/multiplayer/infrastructure/packaged_multiplayer_resync_test.dart) używa dwóch klientów, wspólnej sesji Rust oraz symulowanego transportu. [Test dekodera](../../clients/aonw_flutter/test/features/multiplayer/infrastructure/server_projection_decoder_test.dart) wymusza zwrot odpowiedzi dla innego gracza, meczu, mapy lub zestawu reguł i sprawdza, czy klient odrzuca ją przed zgłoszeniem gotowości.
- [Test sieciowy](../../clients/aonw_flutter/test_live/multiplayer_packaged_starts.dart) zakłada mecz na każdej z pięciu map bez modyfikowania mapy ani scenariusza. Test ogranicza skład do dwóch kont. Po rozłączeniu gościa gospodarz wydaje rozkaz, a nowy klient gościa odtwarza konto i porównuje rewizję, skrót oraz widok jednostek. Na Macu test przeszedł przez Serverpod z automatyczną migracją świeżej bazy PostgreSQL 16 z pgvector w OrbStack. Testy integracyjne i test klienta używały oddzielnych projektów Compose. Każdy nasłuchiwał na losowym porcie adresu `127.0.0.1`. Po zakończeniu skrypt usunął testowe kontenery, sieci i wolumeny.
- Podczas sprawdzenia przez bibliotekę macOS ARM64 wszystkie 31 obsługiwanych podzbiorów miejsc przyjęło pierwsze zlecenie założenia miasta. Po zapisie, wznowieniu i weryfikacji powtórki skróty stanu były zgodne. [Zapis](../../engine/fixtures/persistence/starter_founding_save.json) i [powtórka](../../engine/fixtures/persistence/starter_founding_replay.json) pochodzą z tego przebiegu dla Startera. Osadnik na (2, 1) ma jeszcze jedną turę do ukończenia miasta.

## Wyniki sprawdzeń na macOS ARM64

Na Macu zainstalowano lokalnie Rust 1.97.1, Flutter 3.44.2 z Dartem 3.12.2 i Serverpod CLI 3.4.11. Testy przeprowadzono na kopii roboczej po zmianach. Każdy wiersz opisuje osobny zakres. Osobny przebieg `make bootstrap-start` potwierdził 3 kontrole danych i konfiguracji, 721 testów Rust, 6 testów Dart i 501 testów Fluttera. Testy startu wchodzą w zakres zestawów z tabeli.

| Zakres | Wynik |
|---|---|
| Archiwum `aonw` | 25 testów Dart i 20 testów Fluttera w tymczasowej kopii |
| Silnik Rust | 929 testów w przestrzeni roboczej, formatowanie, Clippy i dokumentacja |
| Biblioteka Dart silnika | 192 testy |
| Klient Flutter | 3224 testy oraz dodatkowe sprawdzenie geometrii i pakietów map. Analiza statyczna i kontrole architektury przeszły |
| Generowanie kodu | Tłumaczenia, protokół, klient serwera, narzędzia testowe i schemat bazy były zgodne po ponownym wygenerowaniu |
| Biblioteki i serwer | 1 test SDK serwera, 45 testów hosta natywnego i 118 testów Serverpoda |
| PostgreSQL w OrbStack | 64 testy integracyjne oraz osobna ścieżka sieciowa SDK i Fluttera. Flutter rozegrał początek sześciu meczów, po jednym dla scenariusza v1 i pięciu map v2 |
| Wydajność | 300 przypadków w [porównaniu wyników silnika](../performance-benchmarks.md) po aktualizacji sygnatur API i limitów alokacji. Pomiary nie obejmują wydajności okna aplikacji na urządzeniu |

## Porównanie grafiki na Apple Silicon

Flutter 3.44.2 na macOS 26.7.3 ARM64 zgłosił początkowo 173 nieudane testy obejmujące 180 obrazów. Pięć dalszych testów zapisywało różnice mimo pozytywnego wyniku. [Porównanie bajtów PNG](../../clients/aonw_flutter/test/game/map_image_golden.dart) przekazuje błędy do zwykłego testu Dart. Bez lokalnych wzorców wszystkie pięć testów zakończyło się błędem przy różnicach od 11 do 107 pikseli. Dla każdego ze 185 obrazów potwierdzono identyczny wynik bajt po bajcie w osobnej kopii klienta z rewizji `c7d2321f`. Porównanie dotyczy klienta docelowego przed i po zmianach. Zgodność całych ekranów z archiwalnym `aonw` pozostaje odrębnym etapem.

[Porównywarka](../../clients/aonw_flutter/test/flutter_test_config.dart) używa na macOS ARM64 [sum SHA-256](../../clients/aonw_flutter/test/support/macos_arm64_goldens.json) dla pary złożonej z oryginalnego PNG i renderu z `c7d2321f`, w tej kolejności. Jeśli którykolwiek obraz się zmieni, Flutter uruchamia zwykłe porównanie pikseli z repozytorium. Oryginalne PNG pozostały bez zmian. Nie dodano tolerancji procentowej.

## Pozostałe prace

Ziarno jest obecnie stałe dla scenariusza. Osobnego zadania wymaga wybór ziarna przez serwer dla każdej nowej partii i sprawdzanie wariantów. Pozostaje porównanie balansu map w dłuższych rozgrywkach, pełna wyprawa z artefaktem, edycja nazw graczy Hotseat i wybór tempa online. Do sprawdzenia pozostaje uruchomienie aplikacji w osobnym oknie macOS. W środowisku testowym są dostępne narzędzia Command Line Tools, a kompilacja aplikacji okienkowej wymaga pełnego Xcode.
