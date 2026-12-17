# M2. Przygotowanie wyprawy, mapa i wyjście z gry

Stan z 18 grudnia 2026 r. Punktem odniesienia jest archiwum `aonw` w wersji `c6473641`. Zmiany dotyczą klienta Flutter po [przywróceniu startu na pięciu mapach](start-m0-m1.md) w `261a122f`. Nie zmieniają protokołu, formatu zapisu ani zasad rozgrywki.

## Od menu do mapy

W trybach Single i Hotseat wróciły tło i nagłówek wyprawy, dwa etapy, karty w rozwijanym wyborze mapy oraz stały pasek na dole. Tryb nadal wybiera się w menu głównym. Zachowano nowe ustawienia, w tym skład i parametry AI. Rozmieszczenie przycisków zależy od szerokości dostępnej w oknie gry.

| Przygotowanie | Pierwsza tura na Starterze | Powrót do menu |
|---|---|---|
| ![Plan wyprawy](../../clients/aonw_flutter/test/features/local_game/presentation/goldens/setup_singlePlayer_phone.png) | ![Zaznaczony wojownik](m2/starter_phone.png) | ![Zapis i wyjście](m2/exit_phone.png) |

Dwa ostatnie kadry pochodzą z testu Fluttera na macOS ARM64 z natywnym silnikiem Rust i widokiem 390 × 844. [Archiwalny kadr](reference-map/phone_map.png) przedstawia późniejszą turę z miastem. Do porównania całego ekranu trzeba jeszcze odtworzyć tę samą turę, kamerę, widoczność i zaznaczenie.

- Przycisk Menu wrócił do lewego górnego rogu. Pasek zasobów rezerwuje dla niego miejsce. Boczny pasek zachowuje kolejność podstawowych ikon i udostępnia nowsze akcje.
- [Wyjście z gry](../../clients/aonw_flutter/test/app/navigation/aonw_router_map_exit.dart) pozwala zapisać lokalną partię, zrezygnować z zapisu albo wrócić na mapę. Błąd zapisu zostawia gracza w oknie z możliwością ponowienia. W grze online okno podaje stan połączenia przy otwarciu i ukrywa lokalny zapis.
- [Zamknięcie badań](../../clients/aonw_flutter/test/features/map/application/map_coordinator_turn_research_test.dart) i przejście do innego panelu zmieniają tylko stan Fluttera. Gracz nadal może wrócić do wymaganej decyzji. Samo przejście nie wysyła rozkazu ani nie zwiększa rewizji meczu.

## Zgodność map i oznaczeń

| Zakres | Wynik |
|---|---|
| [Dane pięciu map](../../tool/check_reference_maps.py) | 2624 heksy i 11 celów. Trzy pola terenu wyliczane przez Rust sprawdza osobno [test natywnego odczytu](../../clients/aonw_flutter/test/features/map/infrastructure/native_reference_maps_test.dart). |
| Tekstury | Na Dravonii, Terenos i Verdantii 16 stron JPEG ma identyczną zawartość i położenie. Sześć stron Myranth zachowuje poprawkę dolnego brzegu dla nieparzystych kolumn oraz archiwalne próbki koloru wszystkich 475 heksów. Starter nie miał tekstury JPEG w archiwum. |
| Geometria | Przywrócono grubość siatki, pojedyncze rysowanie wspólnych krawędzi i ściany wysokości w trybie graficznym. W trybie kafelkowym obrys pokrywa się z mgłą i obszarem kliknięcia. Archiwalne przesunięcie powierzchni o 7,44 px przy powiększeniu 1 powodowało rozbieżność na krawędziach. |
| [Oznaczenia](../../clients/aonw_flutter/test/game/map_marker_parity_test.dart) | 43 powiązania ikon terenu i zasobów. Dziesięć renderów RGBA 160 × 96 zgodnych piksel po pikselu z archiwum na tym samym Macu przy ograniczonym ruchu. Obejmują zaznaczenie, ruch, blokadę, atak, zakładanie miasta, pracę robotnika, handel, eksploatowane pole, inspekcję i ekspansję. |
| Jednostki i [miasta](../../clients/aonw_flutter/test/game/city_marker_label_test.dart) | Przywrócono wygląd pasków zdrowia jednostek, ikony stanów, oznaczenie artefaktu, skalowanie przy zmianie powiększenia i etykietę z nazwą miasta. Liczbę mieszkańców widzi właściciel. |

## Kliknięcie etykiety miasta

Gracz może kliknąć nazwę nad miastem, nawet gdy pod napisem znajduje się sąsiedni heks. W zwykłym trybie nazwa wybiera miasto, także przy obecności garnizonu. Podczas wyboru celu rozkazu klient kieruje kliknięcie na pole miasta. Wybór z palety otwartej nad mapą ma pierwszeństwo przed etykietą.

[Geometria etykiety](../../clients/aonw_flutter/test/game/city_marker_label_test.dart) uwzględnia szerokość nazwy, zaokrąglenia, powiększenie, kolejność rysowania i przycięcie widoku. [Test wejścia](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_city_label_input_test.dart) sprawdza zaznaczenie miasta w dwóch trybach kamery, odrzucenie nieaktualnego identyfikatora oraz wybór trasy kupca.

## Zmiana produkcji

[Okno potwierdzenia](../../clients/aonw_flutter/lib/features/production/presentation/production_change_dialog.dart) otwiera się przy zmianie zadania, jeśli miasto ma już wkład w produkcję lub rezerwację surowców. [Silnik](../../engine/crates/aonw_engine/src/production/commands.rs) przenosi dotychczasowy wkład na nowy cel. Gracz widzi zwalniane zasoby, nową rezerwację i ilości pozostałe w magazynie. Prezentacja korzysta z wariantów i bilansu gracza przekazanych przez Rust.

Archiwum pomijało ponowny wybór tej samej jednostki. Nowy klient pozwala wybrać inny wariant jej zaopatrzenia i potwierdzić zmianę rezerwacji. Identyczny wybór pozostaje bez skutku. Przyspieszanie produkcji oraz ustawienie specjalizacji zachowują własne akcje.

- [Test mapy](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_production_change_test.dart) sprawdza zamknięcie przyciskiem, klawiszem Esc i padem. Katalog zostaje otwarty. Dopiero zatwierdzenie wysyła zlecenie.
- [Test wariantów](../../clients/aonw_flutter/test/features/production/presentation/production_change_preview_test.dart) sprawdza rozliczenie magazynu, ochronę przed powtórnym zatwierdzeniem i unieważnienie wyboru po zmianie danych.
- [Test okna](../../clients/aonw_flutter/test/features/production/presentation/production_change_dialog_test.dart) obejmuje sześć języków, obie orientacje ekranu i tekst w skali 200%.

## Jak sprawdzić

- `make test-reference-start` porównuje mapy z przypiętą rewizją w sąsiednim katalogu `aonw` i uruchamia testy archiwum w tymczasowej kopii. Inną lokalizację wskazuje `AONW_REFERENCE_REPO`.
- `make test-start` uruchamia m.in. natywny odczyt map, testy oznaczeń i etykiet miast oraz przejście od menu do pierwszego rozkazu. Nie wymaga archiwum.
- `make flutter-client-check` sprawdza również obrazy przygotowania wyprawy, sceny Flame i powtórek, analizę statyczną i granice warstw. `make generated-code-check` sprawdza generowane pliki, w tym sześć wersji językowych.

## Dalsze prace

Pozostają punkty A1 i A2 z [planu migracji](plan-migracji.md) oraz weryfikacja zaopatrzenia. Do pokazania stolicy i proporcjonalnego paska zdrowia miasta potrzebne są wiarygodne dane o statusie stolicy i maksymalnym zdrowiu. Osobnego porównania wymaga animacja lupy przy pełnym ruchu.
