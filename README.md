# Analiza bezpieczeństwa infrastruktury jako kodu IaC w środowiskach chmurowych

Materiały do pracy dyplomowej (Wojskowa Akademia Techniczna, Wydział Cybernetyki).
Autor: Szymon Trzaskowski, promotor: dr inż. Kamil Kaczyński.

Repozytorium zawiera infrastrukturę testową AWS zapisaną w języku Terraform, potok CI/CD
uruchamiający narzędzia Checkov, Trivy i KICS oraz wyniki badania opisanego w rozdziałach IV i V pracy.

> **Uwaga:** wersja `vulnerable` zawiera celowo wprowadzone błędy bezpieczeństwa.
> Wszystkie hasła i klucze dostępowe w kodzie są fikcyjne. Kod nie jest przeznaczony do wdrożenia.

## Struktura

| Katalog | Zawartość | Punkt pracy |
| --- | --- | --- |
| `vulnerable/` | infrastruktura z 30 wprowadzonymi błędami (B01-B30), oznaczonymi komentarzami `# Bxx (Kk)` | IV.1, IV.2, IV.4 |
| `fixed/` | ta sama infrastruktura po usunięciu błędów, poprawki oznaczone komentarzami `# Bxx (Kk) - poprawione` | IV.1, IV.4 |
| `.github/workflows/iac-scan.yml` | potok GitHub Actions: 3 narzędzia x 2 wersje infrastruktury | IV.5 |
| `wyniki/raporty-6535ea2/` | surowe raporty JSON narzędzi z ostatecznego pomiaru (przebieg potoku dla commita 6535ea2) | V |
| `wyniki/klasyfikacja-zgloszen.csv` | klasyfikacja wszystkich 240 zgłoszeń według zasad z punktu IV.3 | V.1, V.3 |
| `kontrola/` | pliki kontrolne użyte do ustalenia przyczyn przeoczeń, wraz z wynikami KICS | V.2 |
| `reguly-wlasne/` | reguła własna Checkova uzupełniająca lukę ujawnioną przez błąd B06 | VI.2 |

## Wersje narzędzi

| Element | Wersja |
| --- | --- |
| Terraform | 1.17.2 |
| Dostawca hashicorp/aws | 6.74.0 (plik `.terraform.lock.hcl`) |
| Checkov | 3.4.0 (obraz `bridgecrew/checkov`, przypięty skrótem) |
| Trivy | 0.76.1 (obraz `aquasec/trivy`, przypięty skrótem, reguły wbudowane w wersję) |
| KICS | 2.2.0 (obraz `checkmarx/kics`, przypięty skrótem) |

Dokładne skróty obrazów znajdują się w pliku `.github/workflows/iac-scan.yml`.

## Klasyfikacja zgłoszeń

Plik `wyniki/klasyfikacja-zgloszen.csv` (separator `;`, kodowanie UTF-8) zawiera dla każdego zgłoszenia:
wersję infrastruktury, narzędzie, identyfikator i opis reguły, plik, zasób, klasę oraz numer wykrytego błędu.
Klasy zgłoszeń:

- **wykrycie błędu**: zgłoszenie dotyczy wprowadzonego błędu, a usunięcie wskazanej przyczyny usuwa ten błąd,
- **zasadne spoza listy**: zgłoszenie prawdziwe, dotyczące słabości spoza listy wprowadzonych błędów,
- **konfiguracja zamierzona**: zgłoszenie prawdziwe, lecz dotyczące elementu, który musi mieć taką postać, aby infrastruktura pełniła swoją funkcję,
- **fałszywy alarm**: zgłoszenie nieprawdziwe w kontekście analizowanego kodu.

## Pliki kontrolne

| Katalog | Cel |
| --- | --- |
| `kontrola/1-podstawowe` | przeoczone błędy zapisane w najprostszej postaci |
| `kontrola/2-b02-sid-i-odwolanie` | czy identyfikator `Sid` lub odwołanie w polu `Resource` blokuje wykrycie B02 przez KICS |
| `kontrola/3-b02-upraszczanie` | stopniowe upraszczanie infrastruktury |
| `kontrola/4-b02-pliki` | który plik powoduje przeoczenie B02 |
| `kontrola/5-b02-zasoby-iam` | który zasób z `iam.tf` powoduje przeoczenie B02 |
| `kontrola/6-b02-polityka-b18` | która cecha polityki B18 powoduje przeoczenie B02 |

Wynik: w KICS 2.2.0 obecność polityki IAM odwołującej się do atrybutu `arn` innego zasobnika S3
(błąd B18) uniemożliwia wykrycie publicznej polityki zasobnika z danymi (błąd B02).

## Odtworzenie pomiaru

Pomiar wykonuje potok GitHub Actions uruchamiany przy zmianie katalogów `vulnerable/`, `fixed/`
lub definicji potoku, a także ręcznie (`workflow_dispatch`). Raporty są zapisywane jako artefakty przebiegu.
Poprawność składni obu wersji można sprawdzić bez konta AWS:

```
cd vulnerable
terraform init -backend=false
terraform validate
```
