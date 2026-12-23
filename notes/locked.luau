--!nonstrict
-- Locked notes panel: stays open until unlocked or closed.
-- The host looks callbacks up in the entry, so re-export them from the module.

local core = require("./core.luau")
core.setup("locked")

onOpen = core.onOpen
onClose = core.onClose
update = core.update
onOpenScratchpad = core.onOpenScratchpad
onEdited = core.onEdited
onToggleSort = core.onToggleSort
onFlushNow = core.onFlushNow
onNewNote = core.onNewNote
onRename = core.onRename
onEditorDelete = core.onEditorDelete
onBack = core.onBack
onToggleLock = core.onToggleLock
onClosePanel = core.onClosePanel
onRowHover = core.onRowHover
