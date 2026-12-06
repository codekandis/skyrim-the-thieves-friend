# CHANGELOG

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog 1.1.0][xtlink-keep-a-changelog]
and this project adheres to [Semantic Versioning 2.0.0][xtlink-semantic-versioning].

## [0.6.0] - 2026-12-06

### Added

* dependency on Steelfeathers Papyrus Extensions for direct inventory ownership assignment

### Changed

* ownership processing to assign ownership directly to inventory stacks using `SetFormActorOwner()`, without moving
  items
* result messages to report processed stacks instead of individual items whose ownership has changed
* remaining-stack notifications to use intervals of 50 instead of 10
* current stack information to report the stack amount without dropped and returned item counts

### Removed

* internal ownership processing cell, container, placed container reference and associated quest property
* container validation, inventory transfers, individual item drops and re-additions, and inventory recovery checks
* favorite restoration and dropped and returned item counters

[0.6.0]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.5.0...0.6.0

---
## [0.5.0] - 2026-12-04

### Added

* persistent, form-based stack exclusions stored in the savegame using JContainers
* configurable MCM hotkey (Delete by default) for toggling exclusions directly in inventory and container menus
* selection-aware exclusion hotkey hint with a SkyUI key icon and dynamically updated Include/Exclude label

### Changed

* ownership processing to use persistent stack exclusions instead of predefined item names
* UI script renamed from `ck_TTF_SCPT_SetOwnershipMcm` to `ck_TTF_SCPT_Ui`, including its quest attachment
* menu mode detection renamed to `IsInMenuMode()`

### Removed

* hardcoded, language-dependent item name exclusions

[0.5.0]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.4.0...0.5.0

---
## [0.4.0] - 2026-12-01

### Added

* persistent ownership processing container in a dedicated internal cell, exposed through the `ContainerSetOwnership`
  property
* validation of the ownership container before starting processing
* exclusion of quest item stacks from ownership processing using powerofthree's `Papyrus Extender`
* inventory count validation, error logging and recovery of remaining container contents on interruption or failure

### Changed

* ownership processing to transfer whole stacks into the internal container, then process and return individual item
  references without dropping them into the player's surroundings
* inventory traversal to use a filtered snapshot of eligible stacks instead of querying changing inventory indices
* ownership assignment to reuse the cached player actor base and count only successfully returned stolen items
* result message generation and menu waiting logic to use simplified control flow

### Fixed

* array type mismatches when resuming ownership processing after loading a save by checking array lengths instead of
  comparing arrays against `none`
* progress notification polling continuing after ownership processing has finished or stopped
* handling of empty eligible inventories and stop requests before transferring or dropping items
* restoration of favorite status after interrupted stack processing when items remain in the player inventory
* spelling of the `IsInExcludedStackNames()` function name

[0.4.0]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.3.3...0.4.0

---
## [0.3.3] - 2026-01-09

### Added

* prefixed core logging to the Papyrus log and on-screen notifications
* notifications for skipped favorited inventory stacks
* restoration of favorite status after processing included favorited stacks using powerofthree's `Papyrus Extender`

### Changed

* migration version mappings and excluded stack names to use JContainers `JArray` objects instead of native string
  arrays
* migration version getters renamed to `GetLatestVersion()` and `GetLatestSemVerVersion()`
* progress information retrieval to use a stack data snapshot and wait for initialized values
* shorter progress notifications using consistent inventory stack terminology
* ownership processing function and parameter names to use consistent naming conventions
* ownership processing to yield periodically when reporting remaining stacks

### Fixed

* unnecessary waiting during ownership processing when menus and the console are closed
* persistent MCM initialization flag to prevent repeated initialization of default hotkeys
* premature garbage collection of excluded stack names by retaining the `JArray` during ownership processing and
  releasing it afterwards

[0.3.3]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.3.2...0.3.3

---
## [0.3.2] - 2025-12-19

### Fixed

* initialization and resetting of ownership processing progress values to avoid retaining stale stack information
* ownership processing running state to be set before displaying the start notification

[0.3.2]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.3.1...0.3.2

---
## [0.3.1] - 2025-12-19

### Changed

* progress counter identifiers to consistently refer to inventory stacks

### Fixed

* incorrect total item count in ownership processing progress notifications by storing the current stack size in the
  tracked counter
* display of progress notifications when ownership processing is not running

[0.3.1]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.3.0...0.3.1

---
## [0.3.0] - 2025-12-19

### Added

* MCM control and configurable hotkey for displaying current ownership processing progress
* tracking of the current inventory stack and dropped and returned item counts
* `Meridia's Beacon` to the predefined item exclusions

### Changed

* ownership processing notifications and message boxes to use dedicated functions
* inventory stack processing to reuse a cached player reference when returning items

### Removed

* debug message boxes displayed when configuring ownership processing hotkeys

[0.3.0]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.2.0...0.3.0

---
## [0.2.0] - 2025-12-14

### Added

* option to include favorited items in ownership processing
* default hotkeys for stopping ownership processing and starting it with or without favorited items

### Changed

* separate MCM controls and configurable hotkeys for starting and stopping ownership processing
* ownership processing start notifications to indicate whether favorited items are included or excluded
* renamed ownership processing operations and MCM script identifiers

### Fixed

* busy-waiting while menus or the console are open by adding a short wait to the polling loop
* stopping ownership processing while waiting for menus or the console to close

[0.2.0]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/compare/0.1.0...0.2.0

---
## [0.1.0] - 2025-12-13

### Added

* removal of stolen status from items in the player inventory by assigning ownership to the player
* MCM controls and a configurable hotkey to start and stop ownership processing
* exclusion of favorited items and predefined item names
* pausing of ownership processing while menus or the console are open
* notifications for processing progress and skipped item stacks
* result messages reporting the number of items whose ownership has changed
* dedicated core script for inventory ownership processing
* version mapping and version retrieval functions as a foundation for future migrations

[0.1.0]: https://github.com/codekandis/skyrim-mod-the-thieves-friend/tree/0.1.0



[xtlink-keep-a-changelog]: https://keepachangelog.com/en/1.1.0/
[xtlink-semantic-versioning]: https://semver.org/spec/v2.0.0.html
