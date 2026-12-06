# API_NOTES — выжимка подтверждённых функций

Только то, что есть в официальной документации <https://tinkerlands.com/docs/> на
2026-11-28. Всё, чего здесь нет, считать несуществующим, пока не проверено в игре.
Формат: `Class.Function(параметры)` — назначение.

## Container — предметы

- `Container.Create(width, height)` → новый контейнер заданного размера.
- `Container.Destroy(container, [dropItems=true], [x], [y])` — уничтожить; по умолчанию
  содержимое выпадает у `MY_PLAYER`, если координаты не заданы.
- `Container.Open(container)` / `Container.Close(container)` — открыть/закрыть ванильное окно.
- `Container.GetItem(container, i, j)` → `ItemMap` или `undefined`.
- `Container.GetWidth(container)` / `Container.GetHeight(container)`.
- `Container.DeleteItemAtPosition(container, i, j, amount)`.
- `Container.DeleteItem(container, itemID, amount)`.
- `Container.Import(container, json)` / `Container.Export(container)` → `json`.
- `Container.Clear(container)`, `Container.Exists(container)`.
- `Container.AddForbiddenItemID(container, itemID)` / `GetForbiddenItemIDs(container)`.
- `Container.AddForbiddenItemType(container, itemType)` / `GetForbiddenItemTypes(container)`.

> Функции «положить конкретный предмет в контейнер» в документации нет. Обмен с игроком
> планируется через `Export` → разбор → `Import` (проверяется прототипом).

## Item — стеки и свойства

- `Item.Create(x, y, itemID, [quantity=1], [region], [itemAffix=E_ITEM_AFFIX.normal], [randomAffix=false])`.
- `Item.CreateRecipe(x, y, recipeID, [quantity=1], [region])` — создать результат рецепта.
- `Item.GetProperty(itemMap, itemProperty)` / `Item.SetProperty(itemMap, itemProperty, value)` — `E_ITEM_DATA`.
- `Item.GetData(itemMap, key)` / `Item.SetData(itemMap, key)` — структура данных стека.
- `Item.SetAffix(itemMap, itemAffix)`, `Item.Reforge(itemMap)`.

## Interactable — размещаемые объекты

- `Interactable.Create(x, y, interactableID, [region], [skipChecks=false])`.
- `Interactable.Harvest(x, y, damage, [region], [minePower=1], [doFX=true], [dropLoot=true])`.
- `Interactable.Destroy(x, y, [region], [doFX=true], [dropLoot=true])`.
- `Interactable.SetHP(x, y, hp, [region])`.
- `Interactable.GetPersistentData(x, y, [region])` / `GetPersistentDataIJ(i, j, [region])` → struct.
- `Interactable.SetPersistentData(x, y, struct, [region])` / `SetPersistentDataIJ(i, j, struct, [region])`.

## World / Region — окружение

- `World.GetInteractableID(x, y, [region])`, `World.GetInteractableInstance(x, y, [region])`.
- `World.CanBuildBlock(x, y, [region])`, `World.CanBuildTile(x, y, tileID, [region])`,
  `World.CanBuildInteractable(x, y, interactableID, [region])`.
- `Region.Change(region, [force=false])`, `Region.GetCurrent()`,
  `Region.GetWidth(region)`, `Region.GetHeight(region)`.
- Регионы: `surface` (0), `ship` (1), `caves` (2), `instanced_01` (3).

## GUI / Draw — интерфейс

- `GUI.DrawContainer(x, y, width, height, [sprite], [scale=GUI_SCALE], [castShadow=false])`.
- `GUI.DrawContainerCentered(x, y, width, height, [sprite], [scale], [castShadow])`.
- `GUI.DrawText(x, y, str, [align=7], [color=c_white], [alpha=1], [scale=GUI_SCALE])`
  (align по цифровой клавиатуре: 7 — левый верх, 5 — центр, 3 — правый низ).
- `GUI.DrawButton(x, y, str, [sprite], [callback], [width], [height])` — колбэк по нажатию.
- `GUI.DrawItemSlot(x, y, container, i, j, [filterType=""])` — слот с иконкой предмета.
- `Draw.Sprite(sprite, index, x, y, [xScale=1], [yScale=1], [angle=0], [color=c_white], [alpha=1])`.

## ModInstance — свой объект с колбэками

- `ModInstance.Create(name, onCreate, onUpdate, onDraw, onDrawGUI, onDestroy)` — любые из
  колбэков можно оставить `undefined`.
- `ModInstance.Find(name)`, `ModInstance.Exists(modInstance)`.
- `ModInstance.SetEventOnUpdate/OnDestroy/OnDraw/OnDrawGUI(modInstance, value)`.

## Database

- `Database.GetInteractableData(interactableID, interactableData)`.
- `Database.SetItemData(itemID, itemData, value)`.
- `Database.ForEach(databaseID, callback, [callbackData])` — в колбэк приходит `{ ID, data }`;
  `E_DATABASES`: item = 2, recipe = 4, craft_table = 5, interactable = 7, worldgen = 10,
  biome = 11, structure = 12, loot = 13, block = 0, tile = 1.

## Прочее

- `Game.Pause(enabled)`.
- `Input.DisableMenuInputs(time)` — гасит `K_MENU_LEFT_CLICK`/`K_MENU_RIGHT_CLICK` на время (сек).
- `Entity.AddBuff/RemoveBuff/HasBuff(entity, buffID, [duration])`, `Entity.SetPosition(x, y, entity)`.
- `Tracker.GetDays()`.
- `Mod.ReloadMods()`.
- Макросы: `MY_PLAYER`, `REGION`, `TILE_SIZE` (16p), `GUI_SCALE`, `MOUSE_X`, `MOUSE_Y`,
  `MOUSE_WINDOW_X`, `MOUSE_WINDOW_Y`.
- `CONF.*` — тюнинг мира/игрока/режиссёра/GUI (`CONF.player.MaxHP` и т.п.), значения на v0.2.2.0.

## Глобальные события

- Мод: `OnModLoad`, `OnModUpdate` (каждый кадр), `OnModDraw`, `OnModDrawEnd`, `OnModDrawGUI`,
  `OnModDrawGUIEnd`.
- Мир: `OnWorldGenerationStart`, `OnWorldGenerationEnd`.
- Объекты и мир: `OnPlayerDeath` / `OnMyPlayerDeath` / `OnOtherPlayerDeath`, `OnMobSpawn` /
  `OnMobDespawn` / `OnMobDeath`, `OnNPCSpawn`, `OnItemCreate`, `OnFishingCatch`,
  `OnCookingEnd`, `OnIslandArrive` / `OnIslandFirstArrive` / `OnMainIslandArrive`,
  `OnDayStart` / `OnNightStart`, `OnInteractableCreate` / `OnInteractableDestroy` /
  `OnInteractableHarvest`.

## Custom Scripts (на элементах мода)

- Блоки: `OnBlockGeneration(i, j)` — только при естественной генерации (шаги мира, структуры,
  подземелья), не при постройке игроком.
- Тайлы: `OnTileGeneration(i, j)` — то же.
- Предметы: `OnItemUse(parentEntity, itemMap)`, `OnWeaponTrigger(parentEntity)`,
  `OnWeaponCharged(parentEntity)`, `OnWeaponHit(x, y, parentEntity, objWeapon)`,
  `OnWeaponKill(x, y)`, `OnHookUpdate(parentEntity)`.
- NPC: `OnNPCShopOpen(objGUIShopController)`, `OnNPCCreate(objNPC, shop)`.
- Мобы: `OnMobSpawn()`, `OnMobUpdate()`, `OnMobDeath(objMob)`, `OnMobDraw()`.
