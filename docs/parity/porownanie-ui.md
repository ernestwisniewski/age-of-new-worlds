# Interfejs, okna i oprawa gry

[Plan migracji](plan-migracji.md) · [Scenariusze odbioru](scenariusze-migracji.md)

**W czasie gry wzorcem jest archiwalne `aonw`.** Układ i kolejność informacji mają pozostać znajome dla gracza. Ulepszony ekran opcji zostaje w obecnym kształcie. Poniżej zestawiono zapisane obrazy z repozytorium. Tam, gdzie różnią się język, stan, podkład albo rodzaj testu, można porównać kompozycję. Liczby i puste fragmenty otoczenia nie są dowodem błędu rozgrywki.

## 1. Menu i przygotowanie gry

| Archiwum | Obecny klient |
|---|---|
| ![Menu z narzędziami](reference-menu/phone_menu.png) | ![Menu z osobnymi trybami](../../clients/aonw_flutter/test/features/main_menu/presentation/goldens/menu_phone.png) |

Logo, motyw, obramowania i stopka są bliskie oryginałowi. Proponuję zachować tło i osobne przyciski Single, Online i Hotseat. Przywrócić rozwijane Narzędzia na platformach natywnych, oznaczenie wersji oraz wznowienie aktywnego meczu online. Dostęp do obu edytorów był w `../aonw/lib/menu/main_menu_developer_tools.dart`. [Obecny router](../../clients/aonw_flutter/lib/app/navigation/aonw_router.dart) nie zawiera tych tras. Przywrócić pełną instrukcję dla myszy, dotyku i pada obok obecnego samouczka.

| Archiwum | Obecny klient |
|---|---|
| ![Przygotowanie wyprawy](reference-setup/phone_setup.png) | ![Wybór mapy, trybu i przeciwników](../../clients/aonw_flutter/test/features/local_game/presentation/goldens/setup_singlePlayer_phone.png) |

Odtworzyć nagłówek wyprawy, etapy planu i podsumowania, widoczne karty map i stały dolny przycisk. Wejście z menu od razu wybiera odpowiedni tryb. Zachować nowe opcje przeciwników. Przywrócić tempo, liczbę osób, własne mapy i walidację, jak w S03–S06. Osobno porównać [podsumowanie](reference-setup/phone_review.png), [lobby](reference-setup/phone_lobby.png) i [szybką grę](reference-setup/phone_quickplay.png).

**Opcje objęte ochroną.** Profil, język systemowy i sześć tłumaczeń, skala tekstu, kontrast, ograniczenie ruchu, ustawienia okna, mapa graficzna i kafelkowa, siatka, wysokości, zasoby, miejsca pod miasta, kierunek wzrostu, kamera i jej czułość, animacje, automatyzacja tury, powiadomienia o badaniach, trzy kanały dźwięku, oszczędzanie baterii AI, FPS i powiększenie, pad z przypisaniami i konfliktami, skróty klawiaturowe oraz przywracanie domyślnych wartości. Testować zmianę w menu, w grze, po ponownym uruchomieniu i po resecie. Ochronie podlegają też [dostępność](../../clients/aonw_flutter/test/features/settings/presentation/goldens/settings_phone_accessibility.png), [kamera](../../clients/aonw_flutter/test/features/settings/presentation/goldens/settings_phone_camera.png) i [pad](../../clients/aonw_flutter/test/features/settings/presentation/goldens/settings_phone_gamepad.png).

## 2. Mapa, HUD i sterowanie

| Wzorzec ekranu bez zaznaczenia | Wzorzec okna robotnika |
|---|---|
| ![Archiwalny HUD na mapie](reference-map/phone_map.png) | ![Archiwalny wybór ulepszenia](reference-map/phone_worker.png) |

Oba obrazy pochodzą z archiwum. Potrzebny jest nowy pełny kadr tej samej sceny. [Próba paska żołnierza](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/selection_toolbar_soldier_phone_pl_100.png) i [próba powtórki](../../clients/aonw_flutter/test/features/replay/presentation/goldens/replay_phone.png) weryfikują inne przypadki.

| Element | Co odtworzyć lub utrzymać | Sprawdzenie |
|---|---|---|
| Menu na mapie | W archiwum przycisk Menu, rozwijane opcje, pomoc i powrót. [Dziś](../../clients/aonw_flutter/lib/features/map/presentation/widgets/map_screen_ready.dart) przycisk zębatki otwiera ustawienia, a powrót do menu trafia do ekranu końcowego. | Podczas gry umożliwić powrót i lokalne „Zapisz i wyjdź”. Online pokazać stan synchronizacji. Obecny lokalny zapis online kończy się [brakiem dostępności](../../clients/aonw_flutter/lib/features/map/application/map_coordinator_local_save.dart). |
| Górny pasek i boki | Zasoby, nauka, stabilność, zapasy, tura, zwycięstwo, gracz, awatary i boczny pasek z licznikami. | Kliknięcie i skrót otwierają ten sam panel. Rozwinięcie salda prowadzi do właściwego miasta, surowca lub kontaktu. Zamknięcie zachowuje zaznaczenie. |
| Dół ekranu | Zachować odtworzone [rozkazy](active-unit-orders.md), [podgląd trasy](route-presentation.md), przyciski Anuluj i Potwierdź, miniaturę, licznik i poprzednie/następne działanie. | Porównać stany bez wyboru, heks, stos, własna i obca jednostka, osadnik, robotnik, kupiec, dowódca i miasto. Długie przytrzymanie otwiera opis także bez kursora. |
| Sterowanie | Tapnięcie, długie przytrzymanie, prawy przycisk, przeciąganie, szczypanie i kółko. Enter wybiera cel, M ruch, I inspekcję, R tryb mapy, nawiasy kwadratowe nawigację, spacja akcję, Esc powrót, Tab fokus. | Inspekcja nie kasuje wykonawcy. Ponowny wybór celu nie wydaje rozkazu. Pad respektuje własne przypisania, podłączenie i odpięcie. Przytrzymany przycisk nie zatwierdza następnego okna. |
| Przekazanie i wynik | [Prywatna zasłona](reference-map/phone_handoff.png), [wynik](reference-map/phone_outcome.png), status odzyskiwania połączenia. | Pod zasłoną nie można odczytać ani uruchomić poprzedniego widoku przez klawiaturę, pad czy czytnik ekranu. Po wyniku pozostają wyłącznie dozwolone działania. |

## 3. Produkcja i szczegóły

| Archiwum | Obecny klient |
|---|---|
| ![Warszawa z aktywnym warsztatem](reference-production/phone_production.png) | ![Katalog z wyszukiwaniem i sortowaniem](../../clients/aonw_flutter/test/features/production/presentation/goldens/production_catalog_phone.png) |
| ![Szczegóły warsztatu nad katalogiem](reference-production/phone_building_details.png) | ![Szczegóły warsztatu we Flutterze](../../clients/aonw_flutter/test/features/production/presentation/goldens/production_details_building_phone.png) |

Przywrócić zwarty nagłówek miasta, pasek aktywnego zadania, koszt, postęp, skarbiec i przyspieszenie. Wiersz przy zwykłej skali ma mieścić ilustrację, nazwę, koszt, ETA, szczegóły i akcję. Przy dużym tekście wiersz może rosnąć. Zachować wyszukiwanie, osiem sposobów sortowania budynków, warianty zasobów i przejście do wymagań. W pionie szczegóły otwierają się nad całym oknem, w poziomie nad katalogiem. Wracając, gracz trafia na ten sam produkt. Koszt w szczegółach ma zgadzać się z katalogiem także w przyspieszonym profilu.

**Ważna różnica zachowania.** `../aonw/lib/game/presentation/widgets/city/city_production_request_flow.dart` wymaga potwierdzenia zmiany zadania, gdy zainwestowano produkcję lub zarezerwowano surowce. Obecny [przepływ](../../clients/aonw_flutter/lib/features/production/application/production_workflow_commands.dart) wykonuje przesłaną akcję. Przed wysłaniem przywrócić wybór alternatywy, pokazać obecną i nową rezerwację oraz rozliczenie inwestycji według odpowiedzi Rust. Po zmianie rewizji odświeżyć wycenę i ponownie poprosić gracza o decyzję. Anulowanie wysyła zero komend, szybkie podwójne zatwierdzenie dokładnie jedną.

## 4. Badania i cele

| Archiwum | Obecny klient |
|---|---|
| ![Drzewo technologii z opisanymi odblokowaniami](reference-map/phone_research_tree.png) | ![Obecny układ drzewa](../../clients/aonw_flutter/test/features/research/presentation/goldens/tree_390.png) |
| ![Cele rozwoju i priorytet](reference-map/phone_objectives.png) | ![Cele terenowe](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/objectives_phone.png) |

W drzewie wrócić do widocznych sąsiednich kolumn, łączników, ikon, etapu, odblokowań, kosztu, czasu i akcji na karcie. Przywrócić niebieski akcent badań i [uzasadnienia propozycji](reference-map/phone_research.png). Zachować centrowanie, ścieżkę zależności, szczegóły odblokowań, obsługę pada i pozycję przewijania. Sprawdzić wszystkie 54 technologie oraz osobny moment odkrycia.

Dolna para przedstawia **dwie różne funkcje**. Archiwum podpowiada kolejne kroki rozwoju, a nowy widok pokazuje kontrolę punktów na mapie. Odtworzyć dawną krótką listę z aktywnym priorytetem i zachować inspekcję lokalizacji oraz wskazówki zwycięstwa. Osiem kroków instruktażu pierwszej tury nadal służy objaśnieniu sterowania.

## 5. Imperium, historia i dyplomacja

| Archiwum | Obecny klient |
|---|---|
| ![Imperium z wykresem pierścieniowym](reference-map/phone_empire.png) | ![Imperium z paskami gotowości](../../clients/aonw_flutter/test/features/empire/goldens/empire_phone.png) |
| ![Dziennik ze zwartym filtrem i depeszami](reference-map/phone_activityLog.png) | ![Dziennik z wykresem tur](../../clients/aonw_flutter/test/features/activity/goldens/activity_phone.png) |
| ![Relacje i porównanie państw](reference-map/phone_diplomacy.png) | ![Historia i formularz propozycji](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_phone.png) |

- W imperium przywrócić wykres pierścieniowy z sumą i legendą oraz zwarte podsumowania. Zachować przejście do obiektu, dane porównawcze i tekstową reprezentację dla dostępności.
- W dzienniku przywrócić zwarte zakładki, depesze, ilustracje i wynik walki w wierszu. Zostawić wykres jako rozwijaną sekcję, stronicowanie i przejście do zdarzenia. Na telefonie gracz od razu widzi ostatnie wpisy.
- W dyplomacji odtworzyć nagłówek rozmówcy, korzyści traktatu, powody zmian i porównanie wojska, miast, ekspansji, artefaktów i agresji w zakresie ujawnionym przez silnik. Zachować historię, składanie ofert i osobne formularze wymiany. Prywatne dane rywala pozostają ukryte.

## 6. Wspólne zasady okien

Archiwalny `hud_minimized_popups_provider.dart` grupował sześć rodzin pod znakiem zapytania. Teraz [instruktaż](../../clients/aonw_flutter/lib/features/onboarding/presentation/first_turn_guide_overlay.dart), [odkrycia](../../clients/aonw_flutter/lib/features/research/presentation/research_discovery_overlay.dart) i [dyplomacja](../../clients/aonw_flutter/lib/features/diplomacy/presentation/diplomacy_notice_host.dart) mają osobne mechanizmy powrotu. Dodać jeden koordynator prezentacji we Flutterze. Pozostawić istniejące modele i obsługę zdarzeń.

| Wyzwalacz | Zachowanie i próba odbioru |
|---|---|
| Pierwszy wybór jednostki lub miasta | Instruktaż wskazuje faktycznie zamontowane kontrolki. Minimalizacja zapamiętuje krok, wznowienie działa po zapisie i po zmianie rozmiaru. |
| Wejście w tryb wyboru | Baner dla ruchu, celu ataku, pola miasta, pracy robotnika, kupca lub armii. Minimalizacja zachowuje tryb, Esc wycofuje jeden poziom. |
| Odkrycie technologii | Pokazać ilustrację i odblokowania raz na zdarzenie. Sprawdzić przy turze AI, reconnect, wyciszeniu i powrocie do aplikacji. |
| Wiadomość dyplomatyczna | Odpowiedź otwiera właściwą rozmowę. Wyciszenie nie usuwa historii. |
| Propozycja dyplomatyczna | Wznowienie sprawdza aktualny termin i możliwość odpowiedzi. Oferta wygasła nie wysyła polecenia. |
| Wskazówka automatyzacji | Przywrócenie prowadzi do aktualnej opcji. Samo otwarcie lub zamknięcie nie kończy tury. |
| Pierwszy kontakt, cud, refundacja, walka, rozwój, niedobór | Powiadomienia z ujawnionych zdarzeń. Fokus tylko na znanym obiekcie. Historia zachowuje wpis po zniknięciu karty. |
| Potwierdzenie rozkazu, zmiana produkcji, nadpisanie, usunięcie, wyjście | Odrębne potwierdzenie z jasnym skutkiem. Zablokować mapę pod oknem. Anulowanie przywraca poprzedni fokus. |

Klucz lokalnego okna powinien zawierać sesję, odbiorcę, rodzaj i tożsamość zdarzenia lub celu. Proponowany priorytet to prywatna zasłona, utrata dostępu lub połączenia, wynik, bieżące potwierdzenie, wymagająca odpowiedzi propozycja, komunikat informacyjny. Jedno okno przejmuje wejście. Pozostałe wracają po sprawdzeniu aktualności. Przetestować jednoczesne odkrycie, propozycję i przekazanie tury, a także przewinięcie powtórki przy otwartych szczegółach.

## 7. Grafika, ruch i koszt renderowania

| Obszar | Stan i działanie |
|---|---|
| Grafiki i audio | W obu manifestach te same 711 identyfikatorów klatek. W 100 rekordach zmienił się atlas, łącznie 29 → 64 atlasy. Zgodne bajty 19 plików audio, czterech fontów, logo i korekt animacji. Zachować podział atlasów. Porównać położenie, skalę i czas klatek. |
| Tekstury map | 16 z 22 stron JPEG zgodnych z archiwum. Sześć stron Myranth różni się, zmieniła się też wysokość świata. Przed zmianą porównać łączenia, brzegi, środek heksu, wskazanie kursorem i kamerę. Nie nadpisywać poprawionej geometrii bez testu. |
| Miasto | [Warstwa miasta](../../clients/aonw_flutter/lib/game/map/city_map_layer.dart) rysuje ilustrację i obrys. Odtworzyć klikalną nazwę, populację, gwiazdkę stolicy, HP, znacznik artefaktu i podświetlenie z `city_marker.dart`. Dla nieujawnionych danych pominąć szczegół. Kliknięcie etykiety i heksu wybiera to samo miasto. |
| Cele na mapie | [Warstwa](../../clients/aonw_flutter/lib/game/map/objective_map_layer.dart) rysuje statyczne znaczniki. Połączyć po ID z [postępem gracza](../../clients/aonw_flutter/lib/features/map/read_model/player_victory_view.dart). Zaktualizować kontrolę, spór, utrzymanie i ukończenie. Wyczyścić kolor i licznik przy utracie informacji. |
| Mgła | W archiwum `shaders/fog_of_war.frag` dodaje animowany szum. [Obecna warstwa](../../clients/aonw_flutter/lib/game/map/fog_map_layer.dart) używa rozmytych ścieżek. Przywrócić efekt przy włączonych animacjach, zachować wariant statyczny przy ograniczeniu ruchu i braku obsługi. Efekt nie odsłania nowych współrzędnych. |
| Efekty | Sprawdzić warstwy z [inwentarza](rendering-and-input-inventory.md), w tym etykiety, palety, granice, drogi, epoki, trasę wieloturową, ducha jednostki, chmury, marsz, pracę, walkę i liczby obrażeń. Dopasować dźwięk do akcji bez powtórzeń przy ponownej synchronizacji. |
| Pamięć | [Loader](../../clients/aonw_flutter/lib/features/map/infrastructure/map_reference_bundle_loader.dart) wczytuje wszystkie strony, a [warstwa](../../clients/aonw_flutter/lib/game/map/static_map_layers.dart) je dekoduje. Dla Dravonii 4 bajty na piksel dają około 61,35 MiB samych obrazów. To wyliczenie z manifestu. Obecna próba pełnego HUD-u używa pustej listy stron. Zmierzyć rzeczywistą mapę, potem rozważyć dekodowanie w pobliżu kamery, limit pamięci i zwalnianie po wyjściu. |

### Jak zatwierdzać zgodność

1. Dla każdego ekranu odtworzyć ten sam scenariusz, język, rozmiar, skalę, bezpieczne marginesy, pozycję kamery i moment animacji. Wykorzystać [szablony](../../tool/reference/) na roboczej kopii archiwum. Zacząć od mapy 10×8 z Warszawą, produkcji warsztatu i podglądu robotnika. Dołożyć prawdziwą partię z M1.
2. Przechwycić cały ekran z oknami i mapą. Porównać EN 100% przy 390×844, 1024×768 i 1440×900, gęstość 1. Zweryfikować faktyczny rozmiar widoczny przez Fluttera. Osobno sześć języków, tekst 200%, niski ekran poziomy, kontrast i ograniczenie ruchu.
3. Najpierw zbadać różnice układu, widoczności i nawigacji. Dla zgodnych danych dołożyć porównanie pikseli po obszarach i zapis uzasadnionych wyjątków. W `test/game/failures` są historyczne obrazy różnic dla epok, marszu, pracy i walki. Odtworzyć te cztery testy przed zmianą wzorców. Same pliki nie przesądzają o aktualnym wyniku.
4. Nagrać ruch, zmianę tury, walkę, przewijanie, zmianę widoku mapy i przekazanie urządzenia. Sprawdzić na fizycznym telefonie, tablecie i komputerze z padem. Mierzyć też zimny start, szybki zoom, kolejne otwarcia mapy i pamięć po zamknięciu.
