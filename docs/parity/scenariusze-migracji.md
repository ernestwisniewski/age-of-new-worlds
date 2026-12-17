# Macierz odbioru gry

[Plan migracji](plan-migracji.md) · [Wyniki M0 i M1](start-m0-m1.md) · [Interfejs i okna](porownanie-ui.md)

Statusy opisują punkt wyjścia. Każdy wiersz jest zadaniem do weryfikacji. **Luka** oznacza wykazaną różnicę w ścieżce kodu lub danych. **Porównać** oznacza, że istnieją implementacje do zestawienia. **Zachować** wskazuje funkcję nowego klienta wymagającą ochrony przed regresją. **Sprawdzić** oznacza hipotezę wymagającą uruchomienia. Żaden wiersz nie zaświadcza przejścia testu urządzeniowego.

## Pierwszy test od menu

1. Użyć produkcyjnego katalogu i pakietu aplikacji. Wybrać Single, mapę, kraj, AI i mgłę. Zapisać ziarno, parametry i skróty. Nie podmieniać JSON mapy, listy jednostek, kosztów ani stanu świata.
2. Sprawdzić start dla każdego uczestnika wewnątrz testu Rust i oddzielnie przez jego dozwolony widok. Osadnik ma osiągalne miejsce na miasto z wystarczającym terenem. Sprawdzić co najmniej jedną pełną drogę założenia miasta dla każdego startu, uwzględniając odległość od sąsiadów.
3. Przejść przez wybór technologii, ruch, szkic terytorium, anulowanie, ponowny wybór, potwierdzenie i wymagane zmiany tury. Porównać nazwę, populację, granice, przyrost i koszty. Sprawdzić rzeczywiste działania AI.
4. Zlecić robotnika, dokończyć produkcję, zbudować dostępne ulepszenie. Zapisać w trakcie pracy, zamknąć proces i wznowić. Odtworzyć ten sam fragment. Zestawić postęp, zdarzenia i wynik z nieprzerwaną partią.
5. Powtórzyć na Starter, Dravonii, Myranth, Terenos i Verdantii. Dodać oba tryby tury Single, sekwencyjny hotseat i symultaniczne online. Zmieniać w kolejnych przebiegach gracza startującego i mgłę. Dla ograniczonego czasu CI zachować po jednym prawdziwym starcie na mapę, a pełne kombinacje wykonywać przed wydaniem.

## Uruchomienie partii

| ID | Stan | Przypadek i wynik wymagany do odbioru |
|---|---|---|
| S01 | Luka | Zwykła partia używa deterministycznego startu z [planu](plan-migracji.md). Scenariusze testowe zachowują własne jednostki. Wczytanie używa zapisanego rozkładu. |
| S02 | Luka | Rozmieszczenie dodatkowych zasobów startowych uwzględnia kategorie bonusową, luksusową i strategiczną, zajęte pola, istniejące złoża i cele. Artefakty nie kolidują ze startami ani celami. Test drogi po artefakt i powrotu z ładunkiem. |
| S03 | Luka | Archiwum pozwalało wybierać tempo. [Start lokalny](../../clients/aonw_flutter/lib/features/local_game/infrastructure/local_match_mapper.dart) i [sieciowy](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/multiplayer_match_document_source.dart) pomijają reguły. [SDK](../../packages/aonw_engine_client/lib/src/protocol_match.dart) domyślnie ustawia grę bez limitu i bez rozstrzygnięcia punktowego. Wybierać profil po ID, parametry wyliczać i sprawdzać w Rust. |
| S04 | Luka | Hotseat z dwiema osobami, także na mapie o większej pojemności. Obecny filtr wymaga co najmniej dwóch przeciwników. Przywrócić edycję nazw i składu, w tym człowiek + człowiek + AI. Liczba miejsc i faktycznych graczy to osobne wartości. Zmiana mapy usuwa niepasujące miejsca i jednostki. |
| S05 | Zachować | Wybór kraju, mgły, sposobu rozgrywania tur i trudności oraz osobowości każdego AI. Powrót z podsumowania zachowuje ustawienia. Podsumowanie pokazuje efektywne reguły, liczbę graczy, mapę i aktywne warunki zwycięstwa. |
| S06 | Luka | Oficjalne i własne mapy, podgląd, walidacja przed startem i czytelny błąd dla uszkodzonej mapy. Przywrócić bezpośrednie wznowienie aktywnej partii online z menu po potwierdzeniu dostępu do meczu. |

Wzorzec tempa z `../aonw/packages/aonw_core/lib/game/domain/match_rules/` służy do testu zgodności. Nazwa profilu określa docelowe tempo. Nie nakładać automatycznie limitu czasu rzeczywistego.

| Profil | Scenariusze archiwum | Limit tur | Punkty po limicie | Dominacja |
|---|---|---:|---|---|
| `standard60` | Single i lobby | 120 | tak | 45% przez 10 tur |
| `normal90` | Single, domyślny | 180 | tak | 47% przez 12 tur |
| `long120` | Single i lobby | 240 | tak | 50% przez 14 tur |
| `unlimited` | Single i lobby | brak | nie | 60% przez 5 tur |

Sprawdzić w każdym profilu naukę, wzrost, budowę, pracę robotnika, skalowane cele i odliczanie. Po wznowieniu i po stronie serwera koszt, prognoza oraz rzeczywista tura ukończenia muszą się zgadzać. [Opis tempa](../game-design/pace-profiles.md) zawiera historyczne nazwy implementacji.

## 28 intencji interfejsu

Źródłem są konkretne podtypy `GameIntent` z `../aonw/packages/aonw_core/lib/game/domain/command/`. Wiele z nich nosi historyczny przyrostek `Command`. W tabeli pominięto tylko ten przyrostek. Rozróżnienie jest istotne przy przenoszeniu obsługi do [lokalnego stanu interakcji](../../clients/aonw_flutter/lib/features/map/application/map_interaction_state.dart).

| ID | Intencje archiwum | Zachowanie w nowym kliencie |
|---|---|---|
| I01 | `TileTapped`, `CityTapped`, `SelectTile`, `SelectUnit`, `SelectCity`, `SelectFieldImprovement` | Zmienić lokalny wybór, odczytać szczegóły. W trybie rozkazu wyraźnie oddzielić wskazanie celu od zatwierdzenia. |
| I02 | `FocusTurnStartAction`, `FocusNextPendingAction` | Początek tury wybiera pierwszy priorytet. Ręczne przejście wybiera kolejny dozwolony obiekt, zachowuje cykl i nie wykonuje decyzji. |
| I03 | `ToggleMoveTargeting`, `StartAttackTargeting`, `CancelAttackTargeting` | Lokalny cel, trasa i podgląd z zapytania. Wyjście usuwa szkic i nie anuluje istniejącego rozkazu. |
| I04 | `StartCityFounding`, `CancelCityFounding`, `StartCityWorkedHexSelection`, `CancelCityWorkedHexSelection`, `StartCityExpansionSelection`, `CancelCityExpansionSelection` | Wejście i wyjście z trybu są lokalne. Zapytania Rust zwracają kandydatów. Dopiero zatwierdzona zmiana jest operacją G06 lub G07. |
| I05 | `StartWorkerActionSelection`, `ChooseWorkerImprovementIntent`, `ConfirmWorkerImprovementIntent`, `CancelWorkerActionSelection` | Wybranie pozycji zmienia podgląd. Tylko potwierdzenie uruchamia jedną operację G10. Zamknięcie widoku i przerwanie rozpoczętej pracy to dwie różne akcje. |
| I06 | `StartMerchantTradeRouteSelection`, `CancelMerchantTradeRouteSelection`, `StartMerchantMoveToCitySelection`, `CancelMerchantMoveToCitySelection` | Zachować istniejącą trasę do chwili przyjęcia nowego rozkazu G05. Anulowanie szkicu wraca do kupca. |
| I07 | `StartCommanderMergeSelection`, `CancelCommanderMergeSelection` | Udokumentować osiągalną ścieżkę w archiwum. Lokalne zaznaczenie nie zmienia składu armii. Każda faktyczna zmiana wymaga reguły i komendy Rust. |
| I08 | `CancelResearchSelection` | Szczególny przypadek G12. Rozróżnić zamknięcie okna, odłożenie wyboru i zmianę trwałej decyzji w starszej partii. |

## Komendy i reguły

Poniższe przypadki grupują wszystkie warianty [PlayerCommand](../../engine/crates/aonw_engine/src/application/command.rs). Wspólny test dla każdego wariantu to poprawne wykonanie, nieuprawniony gracz, nieaktualna rewizja i co najmniej jedna odmowa domenowa, jeśli dotyczy. Odmowa nie zmienia stanu świata. Dla akcji sieciowej ponowienie z tym samym identyfikatorem nie może wykonać jej drugi raz. Porównać wynik lokalny i serwerowy dla wszystkich odbiorców. Osobno porównać wynik z archiwum.

| ID | Stan i komendy | Najważniejszy przypadek odbioru |
|---|---|---|
| G01 | Porównać · `MoveUnit`, `AutoExploreUnit` | Ląd, woda, góry, droga, ruch przez kilka tur, zablokowany kolejny krok, skaut, utrata widoczności. Podgląd ma te same koszty i granice tur co wykonanie. Odtwarzać tylko ujawnione odcinki z dowodów ruchu. |
| G02 | Porównać · `SkipUnitTurn`, `FortifyUnit`, `CancelUnitAction` | Cofnięcie pominięcia przywraca wcześniejszy ruch. Sprawdzić ruch w kolejce z pominięciem, rozkaz cykliczny oraz leczenie przy zmianie tury właściciela. Zachować poprawkę [regeneracji](fortified-recovery.md). |
| G03 | Porównać · `AttackHex` | Jednostka i miasto, atak z dystansu, kontratak, odwrót, obrażenia, przejęcie, regeneracja, awans i utrata celu. Porównać zakres zapowiedzi z wynikiem. Potwierdzenie po zniknięciu celu nie wykonuje ataku na inny obiekt. |
| G04 | Sprawdzić · `DetachTroop` | Armia z różnymi rodzajami oddziałów. Odłączenie na legalny heks i brak miejsca. Oddzielnie prześledzić, jak w normalnej partii powstaje armia i jak działa wybór łączenia. Obecność `CommanderMergeSelection` w danych nie dowodzi osiągalności tej akcji. |
| G05 | Porównać · `AssignMerchantTradeRoute`, `MoveMerchantToCity` | Dwa własne miasta, podróż jednorazowa i trasa cykliczna, ETA od silnika, anulowanie, utrata miasta po drodze, rozliczenie zysku dokładnie raz. |
| G06 | Luka · `FoundCity` | Wybrać A przy centrum, następnie B w drugim pierścieniu dostępne tylko przez A. Usunięcie A usuwa B. Odpowiedź na stary szkic nie może przywrócić B. Anulowanie nie zmienia rewizji. Ostateczne potwierdzenie ponownie sprawdza teren, spójność i odległość. |
| G07 | Porównać · `ToggleWorkedHex`, `SelectCityExpansionHex` | Ręczne i automatyczne pola, granica populacji, limit terytorium, wzrost i zmiana preferencji ekspansji. Sprawdzić wyparcie pasywnego plonu i podsumowanie przed oraz po rozliczeniu. |
| G08 | Luka · `StartBuilding`, `StartUnitProduction`, `StartCityProject` | Dostępne i przyszłe pozycje, zmiana celu z inwestycją, alternatywne rezerwacje, niedobór, ograniczenie zaopatrzenia, zablokowane miejsce wystawienia i projekt ciągły. Wybór po ID ma przetrwać zmianę kolejności wyników. |
| G09 | Porównać · `StartWonder`, `RushProduction`, `SetCitySpecialization` | Dwa miasta kończą ten sam cud. Jeden zwycięzca i zgodny zwrot produkcji. Porównać koszt przyspieszenia, nadwyżkę i wpływ specjalizacji na kolejną turę. |
| G10 | Porównać · `SelectWorkerImprovement`, `ConfirmWorkerImprovement`, `CancelWorkerJob` | W [kodzie](../../engine/crates/aonw_engine/src/worker/rules.rs) zarówno wybór, jak i potwierdzenie mogą zacząć pracę. Podgląd ma wysłać zero komend, zatwierdzenie jedną. Anulowanie pracy zachowuje niezależne czynności. |
| G11 | Porównać · `AssignWorkerToHex`, `CancelWorkerAssignment`, `BuildRoad`, `AutomateWorker` | Przydział, odwołanie, zasięg miasta, budowa drogi, koszt przejścia, wyczerpanie ładunków i zmiana celu automatu po zajęciu pola. AI, zapowiedź i rozliczenie używają tych samych plonów. |
| G12 | Luka · `SelectTechnology`, `CancelResearchSelection` | Wymagania, wzajemne wykluczenia, rabat, przeniesienie nadwyżki i zero nauki. Zmiana panelu w czasie oczekującej decyzji bez komendy. Jawne anulowanie starego zobowiązania zachowuje już aktywne badanie. |
| G13 | Porównać · `DeclareWar`, `SendGoldGift` | Pierwszy kontakt, rozejm, wypowiedzenie wojny, prezent ponad saldo. Sprawdzić zmianę relacji, koszt, wygasanie i widoczność dla trzeciego gracza. |
| G14 | Porównać · `SendDiplomaticProposal`, `RespondDiplomaticProposal`, `SendDiplomaticMessage`, `RespondDiplomaticMessage` | Oferta i wiadomość na tej samej turze, przyjęcie, odmowa, wygaśnięcie i opóźniona odpowiedź po reconnect. Właściwa historia, obietnice i reakcja AI, bez ujawnienia prywatnej rozmowy. |
| G15 | Porównać · `OpenResourceTrade`, `OpenResourceExchange` | Zapasy, wydobycie, już zarezerwowane zasoby, wariant płatny i wymiana, niedobór po zmianie oferty, wygaśnięcie umowy. Karta surowca i bilans miasta zgadzają się z rozliczeniem. |
| G16 | Luka startu · `StartArtifactExcavation`, `StoreArtifactInCity`, `TradeArtifact` | Odnaleźć przedmiot w zwykłej grze, wykopać, przenieść z kosztem ruchu, złożyć, wymienić za złoto. Sprawdzić utratę kontroli nad miastem i liczenie unikalnych typów do zwycięstwa. |
| G17 | Porównać · `EndTurn`, `SubmitTurn` | Kolejna tura sekwencyjna, ostatnie zgłoszenie symultaniczne, usunięty uczestnik, AI, utrata fokusu, ponowienie i timeout. Dokładnie jedno rozliczenie i jedna zmiana odbiorcy. |

### Reguły, których nie widać po liście komend

**Zaopatrzenie.** Archiwalne `city_unit_supply_rules.dart` w `packages/aonw_core/lib/game/domain/city` dodaje do populacji żywność netto po kosztach i premiach. [Obecny Rust](../../engine/crates/aonw_engine/src/production/supply.rs) dodaje żywność z pól. Dla populacji 3, plonu 5, utrzymania 1 na osobę, bez premii i przed limitem mapy daje to odpowiednio **5 i 8**. Przypadek kontrolny powinien sprawdzić, czy jednostka przekraczająca 5 zostanie odrzucona zarówno w katalogu, jak i w komendzie. Użyć wspólnego [rachunku netto](../../engine/crates/aonw_engine/src/economy/turn/city_output.rs). Dodać testy z budynkiem, technologią, specjalizacją i wymianą własnej kolejki.

**Cele rozwoju.** Archiwalne `game_objective_catalog.dart` i `game_objective_tracker.dart` zawierają początek, ekspansję, presję oraz pilne cele strategiczne. [Obecne widoki](../../clients/aonw_flutter/lib/features/objectives/presentation/) pokazują cele mapy, wynik i wskazówki zwycięstwa. Odtworzyć niezależnie postęp badań, stolicy, eksploracji, robotnika, ulepszeń, kolejnych miast, sił i stabilności. Rust liczy warunki i postęp według tempa. Flutter układa listę i może ustawić fokus na powiązanym działaniu.

**AI.** [Polityka Rust](../../engine/crates/aonw_ai/src/policy_actions.rs) zawiera odpowiedzi dyplomatyczne. Do sprawdzenia pozostają własne inicjatywy z `ai/diplomacy_ai_initiative.dart`, handel nadwyżkami, specjalizacja i narodowe preferencje z `ai/civilization/civilization_profile_catalog.dart`. Utworzyć sytuacje z nowym kontaktem, wspólnym zagrożeniem, przewagą, deficytem i nadwyżką. Odnotować wybraną akcję i powód. Przeprowadzić serię gier z tymi samymi ziarnami, zmianą miejsc, trudności, osobowości i oszczędzania baterii. Zmierzyć tury do miasta, pierwszej produkcji i badań, bezczynność, liczbę ofert, wyniki i czas tury. Nowa strategia może wybierać inaczej przy zachowaniu deterministyczności i legalności.

**Zwycięstwo.** Doprowadzić do podboju, dominacji, zwycięstwa kulturowego i rozstrzygnięcia punktowego. Osobno sprawdzić remis, utratę progu tuż przed końcem, kilka warunków spełnionych równocześnie, warunek wyłączony i brak limitu. Sprawdzić wyniki, statystyki, historię, powtórkę ostatniej tury i brak komend po zakończeniu.

## Sesja, dane i wydanie

| ID | Stan | Przypadek i wynik wymagany do odbioru |
|---|---|---|
| D01 | Luka | [Zapis lokalny](../../clients/aonw_flutter/lib/features/save_game/application/local_save_store.dart) i powtórki. Ręczne i automatyczne sloty, usuwanie z potwierdzeniem, eksport, import, utrata zasilania w trakcie zapisu, wadliwy plik, odzysk z kopii. Kamerę i stan lokalnych okien skojarzyć z partią i odbiorcą poza stanem silnika. |
| D02 | Luka | Stare JSON z `../aonw/lib/game/infrastructure/persistence/json_game_repository.dart` wymagają odrębnego importera. Rozpoznać wersję, mapę i kompletność danych. Na kopii przekonwertować do sprawdzanego modelu Rust i porównać stan oraz następną turę. Brak danych do pełnego odtworzenia sygnalizować. Nie fabrykować historii i nie nadpisywać źródeł. |
| D03 | Luka | [Powtórka](../../clients/aonw_flutter/lib/features/replay/presentation/replay_screen.dart) ma wspólną mapę, suwak i prędkości 0,5×, 1×, 2×, 4×. Przywrócić krok w obie strony, opisy zdarzeń, znaczniki tur, swobodną kamerę oraz 3×, 10× i 20×. Zmiana perspektywy tylko dla uprawnionych. Przewijanie usuwa stary kontekst. Żadna akcja oglądania nie modyfikuje świata. |
| D04 | Zachować | [Hotseat](hotseat-handoff.md) blokuje mapę, skróty i semantykę do chwili przekazania. Testować również przy otwartym oknie, prywatnej wiadomości, ruchu AI i po wczytaniu. Zmiana osoby czyści dźwięk, fokus, podpowiedzi i prywatne zasoby. |
| D05 | Luka | Konto e-mail i profil pozostają. Przywrócić w kliencie logowanie Google, Apple i Steam dostępne w archiwum. [Serwer](../../server/lib/server.dart) ma obsługę dostawców. Sprawdzić anulowanie, wznowienie, odświeżenie tokenu, zmianę konta i powiązanie historii. |
| D06 | Porównać | Lobby publiczne i prywatne, kod zaproszenia, szybka gra, edycja składu, pełne lobby, wyjście gospodarza, gotowość i zajęcie ostatniego miejsca przez dwóch graczy. Po zmianie składu ten sam zestaw uczestników w poczekalni i grze. |
| D07 | Luka i test | Każda mapa na dwóch klientach, także pasywny odbiorca, wznowienie po przerwaniu i ponowna dostawa tej samej odpowiedzi. Porównać znaczniki rewizji, odrzucić złą mapę lub reguły, ukryć lokalny zapis online. Rozdzielić powrót do menu i poddanie partii. |
| D08 | Sprawdzić | Zweryfikować zgodność zdalnego protokołu przed dekodowaniem przez [transport](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/serverpod_game_transport.dart). Starszy klient, nowszy serwer, zmiana zachowania silnika i nieaktualna mapa muszą dać kontrolowany komunikat. Utrzymać rozdział wersji API, hosta, schematu i zachowania. |
| D09 | Sprawdzić | Migrację bazy przećwiczyć na kopii. Zmapować konta, członkostwa, historię, trwające partie, punkty kontrolne i powtórki. Przeliczyć rekordy i sprawdzić uprawnienia. Niezgodne mecze zachować w obsługiwanym archiwum albo dokończyć na właściwej wersji przed przełączeniem. |
| D10 | Luka | Wrócić do narzędzi z archiwalnych `lib/editor` i `lib/developer`. Tworzenie, edycja, zapis i ponowne otwarcie własnej mapy, walidacja Rust, start partii. Osobno korekty klatek, przesunięć i czasu animacji. Narzędzia ładować dopiero po wejściu. |

### Platformy

Obecny Flutter zawiera tylko projekt startowy macOS. [Skrypt budowania SDK](../../packages/aonw_engine_client/hook/build.dart) wymaga zgodności systemu i architektury z maszyną budującą. Poprzedni klient miał także Windows, Linux, Android, iOS i Web. Zmiana numeracji z `1.1.17+89` na `0.1.0+1` wymaga sprawdzenia kanału aktualizacji i identyfikatorów aplikacji przed publikacją.

| Kolejność proponowana | Zakres i kryterium |
|---|---|
| macOS arm64 | Weryfikacja rzeczywistego artefaktu, adresu API, podpisu, okna, dostępu do danych poprzedniej instalacji i pęku kluczy. Powrót z minimalizacji i ponowna aktywacja. |
| Windows i Linux | Projekty Flutter, właściwa biblioteka Rust, dźwięk, ścieżki zapisów, pełny ekran, pad i wydanie Steam. Przywrócić automatyczne testy budowania, wzorując się na archiwalnym `.github/workflows`. |
| Android i iOS | Budowanie Rust dla właściwych ABI, bezpieczny magazyn, cykl życia, rotacja, dotyk, przerwy audio, pamięć i aktualizacja istniejącej instalacji. Sprawdzić na fizycznych urządzeniach. |
| Web | Wczesny prototyp wykonania Rust w WebAssembly w osobnym workerze, trwałego zapisu przeglądarkowego oraz transportu online. Zweryfikować ograniczenia `dart:io`, FFI, rozmiar i czas startu. Sam wariant Flutter Web nie dostarcza silnika. |

### Rejestrowanie wyniku

Dla każdego ID przechowywać rewizje obu projektów, mapę i ziarno, uczestnika, profil, kroki, oczekiwany i faktyczny wynik, lokalizację testu lub pary obrazów, różnicę oraz decyzję. Stany robocze to „do sprawdzenia”, „odtworzono różnicę”, „naprawiono”, „zweryfikowano” i „celowe odstępstwo”. Ostatni stan wymaga podania przyczyny. Dla UI uwzględnić też język, skalę tekstu, wymiary, tryb sterowania i stan animacji.
