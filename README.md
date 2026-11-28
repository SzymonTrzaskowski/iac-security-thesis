# iac-security-thesis

Materiały do pracy inżynierskiej „Analiza bezpieczeństwa infrastruktury jako kodu IaC w środowiskach chmurowych” (WAT, WCY).

- `vulnerable/` - infrastruktura AWS w Terraformie z celowo wprowadzonymi błędami konfiguracji (B01-B30)
- `fixed/` - ta sama infrastruktura po usunięciu błędów
- `.github/workflows/` - potok CI/CD uruchamiający skanery Checkov, Trivy i KICS

UWAGA: kod w katalogu `vulnerable/` jest celowo niebezpieczny i nie może być wdrażany. Wszystkie hasła i klucze w kodzie są fałszywe.