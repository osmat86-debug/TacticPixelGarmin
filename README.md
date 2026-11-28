# Tactic Pixel 2 — Garmin fenix 6X Pro Solar / 6X Pro / 6 Pro

![Preview](preview_fenix6xpro.png)

Перенесено з циферблата Amazfit Stratos (320×320) на **Garmin fenix 6X Pro / 6X Pro Solar** (280×280 MIP, ID: `fenix6xpro`) із підтримкою **fenix 6 Pro** (260×260 MIP, ID: `fenix6pro`).

## Автоматична збірка через GitHub Actions

При кожному `push` у `main` (або ручному запуску **Actions → Build Garmin Watchface (.prg & .iq) → Run workflow**) автоматично збираються два артефакти:

- **`TacticPixel-fenix6xpro-prg`** (`TacticPixel-fenix6xpro.prg`) — для швидкого встановлення по USB у `GARMIN/APPS/` на **fenix 6X Pro / 6X Pro Solar**.
- **`TacticPixel-ConnectIQ-iq`** (`TacticPixel.iq`) — релізний пакет для завантаження в **Garmin Connect IQ Store** (або як приватний **Beta App**).

> Якщо створити тег формату `v1.0.0`, обидва файли (`.prg` та `.iq`) автоматично прикріпляться до **GitHub Release**.

### Публікація в Garmin Connect IQ (або Beta App для себе)

1. Один раз згенеруйте власний постійний ключ розробника (збережіть `developer_key.der` надійно, не додавайте його в git):
   ```bash
   openssl genrsa -out developer_key.pem 4096
   openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
   base64 -w 0 developer_key.der
   ```
2. У GitHub-репозиторії відкрийте **Settings → Secrets and variables → Actions → New repository secret**, створіть секрет `GARMIN_DEVELOPER_KEY_B64` і вставте туди base64-рядок.
3. Запустіть workflow ще раз і завантажте артефакт **`TacticPixel-ConnectIQ-iq`**.
4. Відкрийте [Connect IQ Developer Dashboard](https://apps.garmin.com/developer/dashboard) → **Upload an App** → завантажте `TacticPixel.iq` і додайте скріншот `preview_fenix6pro.png`.
   - Щоб встановити циферблат **лише собі через телефон без модерації**, позначте його як **Beta App**.

## Встановлення на годинник

1. Підключіть Garmin fenix 6 Pro до комп'ютера USB-кабелем.
2. Скопіюйте `TacticPixel-fenix6pro.prg` у папку `GARMIN/APPS/` на годиннику.
3. Безпечно від'єднайте годинник — циферблат з'явиться у списку циферблатів.

## Локальна збірка (VS Code)

1. Встановіть VS Code + розширення **Monkey C** і Connect IQ SDK (через SDK Manager), завантажте пристрій **fenix 6 Pro**.
2. `Ctrl+Shift+P` → *Monkey C: Generate a Developer Key* (один раз).
3. Відкрийте цю папку → `Ctrl+Shift+P` → *Monkey C: Build for Device* → `fenix6pro`.
   Або з терміналу:
   ```bash
   monkeyc -f monkey.jungle -d fenix6pro -o TacticPixel.prg -y developer_key.der -w -l 2 -O 2
   ```

## Що де на екрані

- **Верхні 8 смужок** — прогрес кроків до мети
- **Нижні 8 смужок** — заряд батареї
- **7 блоків** — день тижня (Пн = 1 … Нд = 7)
- **WT** — температура (Garmin Weather)
- **HR** — пульс
- **DIS** — дистанція (км/милі за налаштуваннями годинника)
- **STEPS** — кроки
- **PW** — батарея (%)
- **CKL** — калорії
- **Секунди** показуються лише коли годинник активний (після підняття руки).
