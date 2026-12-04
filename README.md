# XuperTV PC

Ejecuta el APK **Xuper Crystal Mod** (`com.xuper.crystaljnc`) en Windows 10/11, en una ventana propia, con **ratón y teclado**, sin permisos de administrador.

> Este repositorio contiene **solo las herramientas** (lanzador, instalador y scripts). No incluye el APK de la app ni el de la VPN: usá tus propias copias.

---

## Requisitos

- Windows 10 (1903+) u 11, 64 bits, con virtualización (Hyper-V / WHPX) activa.
- ~4 GB de RAM libres y ~8 GB de disco.
- Conexión a Internet.
- Cuenta gratuita de **Windscribe** (la app necesita salir por **Canadá**).
- **Sin** permisos de administrador.

## Puesta en marcha

1. **Entorno Android** (~1,9 GB):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\install.ps1
   ```

2. **APK de la app**: copialo a `app\XuperCrystalMod-v2.apk`.

3. **VPN dentro del emulador** (solo afecta al emulador, no al PC):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\install_vpn.ps1
   ```

   Después, en la ventana del emulador: abrí **Windscribe**, iniciá sesión, elegí **Canadá** y conectá **una vez**.
   A partir de ahí el lanzador la deja en **always-on**: se conecta sola cada vez que arranca el emulador.

4. Abrí el acceso directo **Xuper Crystal PC** del Escritorio (o `Abrir Xuper Crystal PC.cmd`).
   Arranca en **pantalla completa sin bordes** automáticamente.

## Controles

| Acción | Control |
|---|---|
| Tocar / elegir | **Clic izquierdo** |
| Volver atrás | **Esc** / **Backspace** |
| Volumen | **Ctrl + ↑ / Ctrl + ↓** |
| Escribir (buscador, login) | Teclado normal |
| Salir de pantalla completa | **Win + D** (o `Alt + F4` para cerrar) |

## Cómo funciona

El APK es una app de TV cerrada y protegida:

- Su arranque valida que el dispositivo **sea un TV** (`guard()`); en un Android de móvil el proceso se mata solo.
- Solo trae librerías **ARM** (`arm64-v8a` / `armeabi-v7a`), así que no puede recompilarse a `.exe`.
- El servicio exige una **IP de Canadá** para autenticar.

El lanzador:

1. Arranca **Android 11 x86_64** con traducción ARM (`libndk_translation`) y aceleración **WHPX**.
2. Inyecta la feature `android.hardware.type.television` con un `bind-mount` en `/system/etc/permissions` (root del emulador; el APK no se toca).
3. Desactiva `com.android.systemui` (la SystemUI de TV de esta imagen entra en bucle de crashes).
4. Instala el APK si falta y lanza `WelcomeActivity`.

La VPN corre **dentro** del emulador (Windscribe para Android), por lo que no afecta al resto del PC y no necesita drivers de Windows.

## Limitaciones conocidas

- No es un `.exe` nativo: es Android virtualizado.
- Sin la VPN en Canadá la app no autentica (puede mostrar `EF9, Failed to login`).
- Las flechas del teclado no mueven la selección del menú: usá el ratón.
- Sin barra de estado de Android (SystemUI desactivada a propósito).

## Desinstalar

1. Cerrá el emulador.
2. Borrá esta carpeta.
3. Opcional: borrá `%USERPROFILE%\.android\avd\XuperCrystal.avd` y `%LOCALAPPDATA%\Android\Sdk`.

## Aviso legal

El APK es un producto de terceros y no se distribuye aquí. Usalo solo si tenés derecho a ello.
