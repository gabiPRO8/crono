# crono

Despertador horario de la liga Biwenger. Este repo **no** contiene la app: solo un
[GitHub Action](https://docs.github.com/en/actions) que, cada hora, llama al
workflow `ingest-sync` en [Timbal](https://app.timbal.ai) (org 689, project 1686).

## Secretos

En el repo: **Settings → Secrets and variables → Actions → Repository secrets**
(no uses la pestaña **Environments** a menos que el workflow declare `environment:`).

| Name | Obligatorio | Notas |
| --- | --- | --- |
| `TIMBAL_API_KEY` | sí | Solo letras, números y `_`. **No** `TIMBAL API KEY`. Valor `t3_sk_…` de Timbal. |
| `TIMBAL_ORG_ID` | no | Por defecto `689` |
| `TIMBAL_PROJECT_ID` | no | Por defecto `1686` |
| `TIMBAL_APP_URL` | no | Origen del env, p.ej. `https://proj-env-2002.deployments.timbal.ai` para `/api/scout/sync` |

## Probar

Actions → **hourly ingest** → **Run workflow**.

El schedule es `30 * * * *` (minuto 30 de cada hora, UTC = `:30` en Madrid).
