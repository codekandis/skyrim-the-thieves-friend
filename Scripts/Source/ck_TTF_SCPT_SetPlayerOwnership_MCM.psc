scriptName ck_TTF_SCPT_SetPlayerOwnership_MCM extends SKI_ConfigBase

ck_TTF_SCPT_Core Property Core Auto

int _setPlayerOwnershipHotkey

int _optionSetPlayerOwnership
int _optionSetPlayerOwnershipHotkey

event OnConfigInit()
    ModName = Core.ModName

    Initialize()

    if ( _setPlayerOwnershipHotkey != 0 )
        RegisterForKey( _setPlayerOwnershipHotkey )
    endIf
endEvent

event OnPageReset( string asPage )
    SetCursorFillMode( TOP_TO_BOTTOM )

    AddHeaderOption( "Inventory" )

    if ( Core.IsSetPlayerOwnershipOfPlayerInventoryRunning == true )
        _optionSetPlayerOwnership = AddTextOption( "Set Player Ownership", "Stop" )
    else
        _optionSetPlayerOwnership = AddTextOption( "Set Player Ownership", "Run" )
    endIf
    _optionSetPlayerOwnershipHotkey = AddKeyMapOption( "Hotkey", _setPlayerOwnershipHotkey )
endEvent

event OnOptionSelect( int aiOption )
    if ( aiOption == _optionSetPlayerOwnership )
        Core.SetPlayerOwnershipOfPlayerInventoryToggling()

        return
    endIf
endEvent

event OnOptionKeyMapChange( int aiOption, int aiKeyCode, string asConflictControl, string asConflictName )
    if ( aiOption == _optionSetPlayerOwnershipHotkey )
        UpdateSetPlayerOwnershipHotkey( aiKeyCode )

        return
    endIf
endEvent

event OnKeyDown( int aiKeyCode )
    if ( true == Utility.IsInMenuMode() || true == UI.IsMenuOpen( "Console" ) )
        return
    endIf

    if ( aiKeyCode == _setPlayerOwnershipHotkey )
        Core.SetPlayerOwnershipOfPlayerInventoryToggling()

        return
    endIf
endEvent

function Initialize()
    _setPlayerOwnershipHotkey = 0

    _optionSetPlayerOwnership       = 0
    _optionSetPlayerOwnershipHotkey = 0
endFunction

function UpdateSetPlayerOwnershipHotkey( int aiKeyCode )
    if ( _setPlayerOwnershipHotkey != 0 )
        UnregisterForKey( _setPlayerOwnershipHotkey )
    endIf

    _setPlayerOwnershipHotkey = aiKeyCode

    if ( _setPlayerOwnershipHotkey != 0 )
        RegisterForKey( _setPlayerOwnershipHotkey )
    endIf
endFunction