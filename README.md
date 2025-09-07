¡Qué bueno que te gustó! 🚀
Aquí tienes un **README.md** pensado para tu repositorio con el script de la GUI para QMK:

````markdown
# QMK Helper GUI · Lily58

Interfaz gráfica simple en **Python (Tkinter)** para manejar los comandos de QMK en Linux Debian sin depender de la terminal.  
Pensado para el teclado **Lily58** con keymap `bodegafresh_latam`, aunque puede adaptarse fácilmente a otros.

![screenshot](./screenshot.png)

---

## ✨ Características

- Botones directos para:
  - `qmk clean`
  - `qmk compile -kb <keyboard> -km <keymap>`
  - `qmk flash -kb <keyboard> -km <keymap>`
- **Logs en vivo** en ventana, con:
  - Limpieza de códigos ANSI
  - Colores según tipo de mensaje (comando, paso, OK, warning, error)
- **Ruta editable** con selector gráfico
- Botón de **copiar log** al portapapeles
- Fuente monoespaciada y scroll horizontal/vertical
- Botón **Flashear** bloqueado hasta una compilación exitosa ✅

---

## 📦 Requisitos

1. **Python 3** con Tkinter:
   ```bash
   sudo apt update
   sudo apt install -y python3 python3-tk
````

2. **QMK CLI** instalado y configurado:

   ```bash
   pipx install qmk
   qmk setup
   ```

3. Repositorio de QMK clonado:

   ```bash
   git clone https://github.com/qmk/qmk_firmware.git ~/git/qmk_firmware
   ```

---

## 🚀 Uso

1. Clona este repositorio y entra en él:

   ```bash
   git clone git@github.com:bodegafresh/qmk-utils-ui.git
   cd qmk-utils-ui
   ```

2. Ejecuta la interfaz:

   ```bash
   python3 qmk_gui_pretty.py
   ```

3. Ajusta la **ruta de trabajo**, **keyboard** o **keymap** si es necesario.

4. Flujo sugerido:

   1. `Compilar`
   2. Si el build fue exitoso, presiona `Flashear`
   3. Conecta la mitad del teclado en modo bootloader y espera la magia ⚡

---

## 📸 Capturas

Compilación exitosa y lista para flashear:

![log](./screenshot_log.png)

---

## 🔧 Personalización

* Cambia los valores por defecto en:

  ```python
  DEFAULT_PATH = "/home/usuario/git/qmk_firmware/keyboards/lily58/keymaps/bodegafresh_latam"
  DEFAULT_KB   = "lily58"
  DEFAULT_KM   = "bodegafresh_latam"
  ```

* El resaltado de colores puede ajustarse en las **tags** del widget `Text`.

---

## 📝 Licencia

MIT © 2025 - Hecho con ❤️ para simplificar la vida de quienes flashean teclados QMK.
