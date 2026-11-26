# Night City Bike Handling — Cyberpunk 2077

Небольшой набор твиков, который делает мотоциклы в Cyberpunk 2077 (2.5) **управляемыми**:
глубокий наклон в дуге, внятный ручник, нормальное торможение, без пробуксовки на старте
и с адекватной максималкой.

Сделано под себя, но выложено для таких же страдальцев. Всё обратимо, всё с бэкапами.

---

## Требования

| Компонент | Зачем |
|---|---|
| [Cyber Engine Tweaks (CET)](https://www.nexusmods.com/cyberpunk2077/mods/107) | консоль + Lua-моды |
| [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) | загрузчик плагинов |
| [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197) | читает `.yaml`-твики |
| [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511) | компиляция скриптов (нужен самому GVF) |
| [General Vehicle Fixes (GVF)](https://www.nexusmods.com/cyberpunk2077/mods/31813) | база физики машин/байков |
| [Cyber Vehicle Overhaul (CVO)](https://www.nexusmods.com/cyberpunk2077/mods/3016) | база физики, которую мы патчим |

Игра: **Cyberpunk 2077 2.5** (сборка 3.0.x). На других версиях значения могут не совпасть.

---

## Что изменено относительно ВАНИЛЫ

| Параметр | Ваниль | Здесь |
|---|---|---|
| `bikeMaxTilt` (глубина наклона) | 41° | **79°** |
| `bikeTiltSpeed` (скорость наклона) | 83 | **225** |
| `bikeTiltReturnSpeed` (возврат в вертикаль) | 83 | **110** |
| `maxWheelTurnDeg` (угол руля, Arch) | 64° | **50°** |
| `maxWheelTurnDeg` (Kusanagi) | 54° | **38°** |
| `airResistanceFactor` (Arch) | ~0.8 | **0.55** |
| `burnOutGripBonus` (сцепление на старте) | 7 | **7 (ваниль, не буксует)** |
| Тормоз передний (Arch) | 600 | **1100** |
| Тормоз задний (Arch) | 600 | **1000** |
| Тормоз (Brennan/Kusanagi) | 840/650 | **1200** |
| `momentOfInertia` (Arch) | 220/42/210 | ваниль (GVF задирал до 220/84/420) |

Ручник (`HandbrakeFrictionModifier_2w`): `lat 2.8`, `long 2.6`, `blendOut 0.3` —
машину не крутит на 180°, но и не «лёд».

---

## Что изменено относительно CVO

CVO в рантайме перетирает TweakDB, поэтому часть правок живёт **в его модулях**
(`bin/x64/plugins/cyber_engine_tweaks/mods/Cyber Vehicle Overhaul/modules/*.lua`).
Патч делает `tools/patch-cvo.ps1`.

### Arch Sport (`arch_superbike_tweak.lua`)

| Поле | Было в CVO | Стало |
|---|---|---|
| `MaxTorque` | 245 | **285** |
| `airResistanceFactor` | 0.70 | **0.55** |
| `BikeMaxTilt` | 45 | **79** |
| `BikeTiltSpeed` | 92 | **225** |
| `BikeTiltReturnSpeed` | 97 | **110** |
| `MomentOfInertia` | (220, 142, 310) | **(220, 42, 210)** |
| `WheelsFrictionMapToSet` | `DirtTire` | **`Default`** |
| `burnOutGripBonus` | 4.0 | **7.0** (ваниль) |
| `gripBonusMaxLaunchSpeed` | 1.75 | **9.75** (ваниль) |
| `gripBonusMaxSpeedMultiplier` | 1.1 | **1.9** (ваниль) |
| `ForwardWeightTransferFactor` | 0.01 | **1.0** (ваниль) |
| `MaxBrakingTorqueFront` | 600 | **1100** |
| `MaxBrakingTorqueRear` | 600 | **1000** |
| `BrakingFrictionFactor` | 0.75 | **1.25** |
| `MaxHandbrakeTorque` | 1000 | **не тронут** |

### Arch Jackie (`arch_superbike_jackie_tweak.lua`)

То же самое, но `MaxTorque` **295** и `airResistanceFactor` **0.54**.
Плюс раскомментирован `TweakDB:SetFlat(... maxBrakingTorque, MaxBrakingTorqueRear)` —
в оригинале задний тормоз у Джеки вообще не применялся.

### Brennan / Kusanagi / Brennan 650S

| Поле | Было | Стало |
|---|---|---|
| `WheelsFrictionMapToSet` | `DirtTire` | **`Default`** |
| `ForwardWeightTransferFactor` | 0.01 | **1.0** |
| `MaxBrakingTorqueFront` | 840 / 650 / 840 | **1200** |
| `MaxBrakingTorqueRear` | 460 / 550 / 460 | **850** |
| `BrakingFrictionFactor` | 0.8 / 0.9 / 0.82 | **1.3** |

---

## Что отключено в GVF

Эти два файла душат наклон байка (перетирают `bikeMaxTilt`/`bikeTiltSpeed`):

```
r6/tweaks/General Vehicle Fixes/Feature/DriveModelData.yaml        -> DriveModelData.yaml.off
r6/tweaks/General Vehicle Fixes/Base/DriveHelpers/RotationLimiter.yaml -> RotationLimiter.yaml.off
```

Если они включены — наклон байка пропадает. Машины при этом теряют часть правок GVF,
но ручник Caliburn/экзотики у нас всё равно переопределён в `car_handbrake.yaml`.

Также в `GVF/Base/Downforce/bike.yaml` у `DynamicDownforceHelper_Bike` обнулены
`maxSpeedFactorGround` и `maxSpeedFactorAir` (0.0 / 0.0 вместо 0.1 / -0.9) —
иначе байк прижимается и не наклоняется. Полностью удалять хелпер нельзя: байк не поедет.

---

## Установка

1. Установите **CET, RED4ext, TweakXL, redscript** (через Vortex).
2. Установите **General Vehicle Fixes** и **Cyber Vehicle Overhaul** (через Vortex).
3. Скопируйте папку `r6/tweaks/zz_bike_brake_fix` в:

   ```
   Cyberpunk 2077/r6/tweaks/zz_bike_brake_fix
   ```

4. Запустите патч CVO (PowerShell):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\patch-cvo.ps1
   ```

   Скрипт сам найдёт папку игры (или спросит путь), сделает `.bak` и применит замены.
   Если CVO стоит в нестандартном месте — передайте путь:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\tools\patch-cvo.ps1 -GamePath "C:\путь\к\Cyberpunk 2077"
   ```

5. Отключите два файла GVF (переименуйте в `.off`):

   ```
   r6\tweaks\General Vehicle Fixes\Feature\DriveModelData.yaml
   r6\tweaks\General Vehicle Fixes\Base\DriveHelpers\RotationLimiter.yaml
   ```

6. Обнулите downforce у байков в `GVF\Base\Downforce\bike.yaml`:
   `maxSpeedFactorGround: 0.0`, `maxSpeedFactorAir: 0.0`.

7. Запустите игру (не через Vortex — см. ниже).

---

## Важно: Vortex

Vortex считает файлы CVO/GVF своими и при **Deploy** вернёт оригиналы, а наши `.off`
перезапишет. Варианты:

- не нажимать Deploy после установки;
- или после каждого Deploy заново запускать `tools/patch-cvo.ps1` и заново переименовывать GVF-файлы;
- или отключить авто-деплой в настройках Vortex.

Бэкапы оригиналов CVO скрипт кладёт рядом: `*.lua.bak`, откат — `tools/restore-cvo.ps1`.

---

## Тюнинг под себя

Все значения — в `r6/tweaks/zz_bike_brake_fix/*.yaml` (TweakXL) и в патче CVO.

| Хочется | Крутить |
|---|---|
| Глубже/мельче наклон | `bikeMaxTilt` (сейчас 79) |
| Быстрее/медленнее заваливается | `bikeTiltSpeed` (225) |
| Байк долго выпрямляется | `bikeTiltReturnSpeed` (110) |
| Ручник скользит | `rearWheelsLatFrictionCoef` (2.8) |
| Ручник слабо тормозит | `rearWheelsLongFrictionCoef` (2.6) |
| Тормоз резче | `MaxBrakingTorqueFront/Rear` и `BrakingFrictionFactor` в CVO (сейчас 1100/1000/1.25) |
| Больше максималка | `MaxTorque` и `airResistanceFactor` в CVO |

**Внимание:** `bikeMaxTilt`/`bikeTiltSpeed`/`bikeTiltReturnSpeed` — в **градусах**,
а не радианах. Значение `1.0` = 1 градус (наклона не будет).

---

## Откат

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\restore-cvo.ps1
```

Плюс удалить `r6/tweaks/zz_bike_brake_fix` и вернуть GVF-файлы из `.off`.

---

## Лицензия

Наши файлы (в `r6/tweaks/zz_bike_brake_fix` и скрипты в `tools`) — MIT.
Файлы CVO не распространяются: скрипт только патчит вашу локальную копию.
