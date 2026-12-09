# Zadanie 0.5: Popsuty skrypt

Co nie działało:

- mkdir -p $KATALOG: bez cudzysłowu powstały dwa katalogi (moje, pliki). zmieniłem na: "$KATALOG".

- $KATALOG/notatka.txt: błąd „ambiguous redirect” przez rozbicie zmiennej na słowa. zmieniłem na: "$KATALOG/notatka.txt".
- $SRODOWSKO: literówka dawała pusty napis zamiast sit. poprawna nazwa $SRODOWISKO.
grep "\.page$": brak plików .page który zatrzymywał skrypt. Naprawa: || true wewnątrz nawiasu i sprawdzenie, czy pliki.txt istnieje.

Co robią opcje

-e: kończy skrypt po poleceniu z niezerowym kodem.
-u: traktuje nieustawioną zmienną jako błąd.
-o pipefail: kod potoku to kod pierwszego polecenia, które zawiodło.

# Zadanie 1: przejdź pipeline DT – rozwiązanie

| # | Scenariusz |
|---|------------|
| 1 | Otwierasz PR z `feature/ABC-1` do `sit` |
| 2 | PR z punktu 1 zostaje zmergowany do `sit` |
| 3 | Otwierasz PR z `feature/ABC-2` do `release/3.3` |
| 4 | Ktoś pushuje cherry-picka na `support/3.2.1` |
| 5 | Ktoś odpala ręcznie `run-script` z `ORGNAME=UAT` i `SCRIPTNAME=fix.apex` |

---

## 1. PR z `feature/ABC-1` do `sit`

| Pole | Wartość |
|------|---------|
| Trigger | `pull-requests` → `feature/*` |
| Stepy (po kolei / równolegle) | Równolegle: `ValidateDeployToDetectedEnv` + `TestRun-DetectedClassesOnly` |
| Obraz | `basob/enxoo_cli:latest` |
| USERNAME | `BSS_SIT_USER` |
| CLIENT_ID | `BSS_SIT_CLIENT_ID` |
| SFDX_TAG | `sit` |
| CURRENT_REL_BRANCH | `sit` |
| USED_KEY | `NEW_SERVER_KEY` |
| Co ostatecznie robi | Walidacja na orgu SIT: `deployHelper.py` w trybie `branchPackage` + `--runDetectedTests` |

---

## 2. Merge PR do `sit`

| Pole | Wartość |
|------|---------|
| Trigger | `branches` → `sit` |
| Stepy (po kolei / równolegle) | Po kolei: 1) `DeployToDetectedEnv`, 2) `Add Jira Fix Version to stories` |
| Obraz | `basob/enxoo_cli:latest` (oba stepy) |
| USERNAME | `BSS_SIT_USER` (tylko step 1; step 2 nie ustawia credentiali) |
| CLIENT_ID | `BSS_SIT_CLIENT_ID` (tylko step 1) |
| SFDX_TAG | `sit` (tylko step 1) |
| CURRENT_REL_BRANCH | `sit` (tylko step 1) |
| USED_KEY | `NEW_SERVER_KEY` (tylko step 1) |
| Co ostatecznie robi | **Step 1:** prawdziwy deploy na org SIT. **Step 2:** dodaje fix version do stories BSS z commitów merge'a |

---

## 3. PR z `feature/ABC-2` do `release/3.3`

| Pole | Wartość |
|------|---------|
| Trigger | `pull-requests` → `feature/*` |
| Stepy (po kolei / równolegle) | Równolegle: `ValidateDeployToDetectedEnv` + `TestRun-DetectedClassesOnly` |
| Obraz | `basob/enxoo_cli:latest` (oba stepy) |
| USERNAME | `RELEASE_3_4_USER` |
| CLIENT_ID | `RELEASE_3_4_CLIENT_ID` |
| SFDX_TAG | `v34` |
| CURRENT_REL_BRANCH | `devRelease/v3.4` (fallback w `authToEnv`) |
| USED_KEY | `SERVER_KEY` |
| Co ostatecznie robi | Walidacja `checkOnly` + testy wykrytych klas, ale na orgu release 3.4 i względem `devRelease/v3.4`, a nie `release/3.3`. |

### Co się wywala i dlaczego (o tym mówił Tomek)?

- `release/3.3` nie pasuje do żadnego warunku `setCredentials`, więc wchodzi gałąź `else`, która bierze `CURRENT_VERSION=3.4`, a nie wersję z gałęzi docelowej.
- `setCredentials` nie ustawia `CURRENT_REL_BRANCH`, więc wypełnia go fallback w `authToEnv`.
- `release/*` w sekcji `branches` się **NIE** odpala, bo to nie push.

### Co można zrobić?

- Dodać osobny warunek dla branchy `release/`, `support/`.
- Wyłączyć ich walidację w triggerze.

---

## 4. Cherry-pick na `support/3.2.1`

| Pole | Wartość |
|------|---------|
| Trigger | `branches` → `support/*` |
| Stepy (po kolei / równolegle) | Jeden step: `&addPatchReadyToJira` (name w pliku: "DeployToDetectedEnv", co jest mylące, bo nic nie deployuje) |
| Obraz | `basob/enxoo_cli:latest` |
| USERNAME | – |
| CLIENT_ID | – |
| SFDX_TAG | – |
| CURRENT_REL_BRANCH | – |
| USED_KEY | – |
| Co ostatecznie robi | Tylko Jira: dodaje label `Patch_Ready` |

---

## 5. Ręczny `run-script` (`ORGNAME=UAT`, `SCRIPTNAME=fix.apex`)

| Pole | Wartość |
|------|---------|
| Trigger | `custom` → `run-script` |
| Stepy (po kolei / równolegle) | `&runApexScript`; after-script: `sendNotification` |
| Obraz | `dominikazawislakenxoo/sfdxci:latest` |
| USERNAME | `UAT_USER` |
| CLIENT_ID | `UAT_CLIENT_ID` |
| SFDX_TAG | `auto` |
| CURRENT_REL_BRANCH | - |
| USED_KEY | - |
| Co ostatecznie robi | `sfdx force:apex:execute -f scripts/apexSteps/fix.apex` na orgu UAT, potem powiadomienie na czat |

---

# Zadanie 2: odpowiedź

Scenariusze 1 i 2 dały credentiale SIT, a scenariusz 3 trafił do gałęzi `else` z `RELEASE_3_4_USER`, `v34` i `devRelease/v3.4`, bo wersja jest brana z `CURRENT_VERSION`, a nie z gałęzi docelowej.

Wynik różnił się od tabeli tylko w `USED_KEY`, który był pusty, bo skrypt przypisuje mu wartość klucza, a nie nazwę.

`CURRENT_REL_BRANCH` w scenariuszu 3 zgadza się tylko dzięki dopisanemu fallbackowi z `authToEnv`, sam `setCredentials` zostawia go pustym.

Linia `echo "${!USERNAME}"` z `-e BSS_SIT_USER=test@dt.sit` zwraca `test@dt.sit`, a bez tej zmiennej zwraca pusty string bez błędu. Więc w `authToEnv` sfdx dostałby puste `-u`/`-i` i logowanie by się nie udało, co jest przyczyną błędu przy PR do `release/` i `support/`.
