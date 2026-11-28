# Tactic Pixel 2 — Garmin fenix 6 Pro

![Preview](preview_fenix6pro.png)

Перенесено з циферблата Amazfit Stratos (320×320) на Garmin **fenix 6 Pro** (260×260 MIP).

## Автоматична збірка через GitHub Actions

При кожному `push` у `main` (або ручному запуску **Actions → Build Garmin Watchface (.prg) → Run workflow**) автоматично збирається готовий файл `TacticPixel-fenix6pro.prg`:

1. Відкрийте вкладку **Actions** у цьому репозиторії.
2. Оберіть останній успішний запуск **Build Garmin Watchface (.prg)**.
3. У розділі **Artifacts** завантажте архів `TacticPixel-fenix6pro` і розпакуйте `.prg`.

> Якщо створити тег формату `v1.0.0`, файл `.prg` також автоматично прикріпиться до **GitHub Release**.
> За бажанням можна додати свій ключ розробника у *Settings → Secrets and variables → Actions* як `GARMIN_DEVELOPER_KEY_B64` (base64-вміст `developer_key.der`); без нього використовується тимчасовий ключ, якого достатньо для встановлення по USB.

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
