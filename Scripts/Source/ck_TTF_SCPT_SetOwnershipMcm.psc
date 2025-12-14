scriptName ck_TTF_SCPT_SetOwnershipMcm extends SKI_ConfigBase

ck_TTF_SCPT_Core Property Core Auto

int _setOwnershipHotkey

int _optionSetOwnership
int _optionSetOwnershipHotkey

event OnConfigInit()
    ModName = Core.ModName

    Initialize()

    if ( _setOwnershipHotkey != 0 )
        RegisterForKey( _setOwnershipHotkey )
    endIf
endEvent

event OnPageReset( string asPage )
    SetCursorFillMode( TOP_TO_BOTTOM )

    AddHeaderOption( "Inventory" )

    if ( Core.IsSetOwnershipRunning == true )
        _optionSetOwnership = AddTextOption( "Set Player Ownership", "Stop" )
    else
        _optionSetOwnership = AddTextOption( "Set Player Ownership", "Run" )
    endIf
    _optionSetOwnershipHotkey = AddKeyMapOption( "Hotkey", _setOwnershipHotkey )
endEvent

event OnOptionSelect( int aiOption )
    if ( aiOption == _optionSetOwnership )
        Core.SetOwnershipToggling()

        return
    endIf
endEvent

event OnOptionKeyMapChange( int aiOption, int aiKeyCode, string asConflictControl, string asConflictName )
    if ( aiOption == _optionSetOwnershipHotkey )
        UpdateSetOwnershipHotkey( aiKeyCode )

        return
    endIf
endEvent

event OnKeyDown( int aiKeyCode )
    if ( true == Utility.IsInMenuMode() || true == UI.IsMenuOpen( "Console" ) )
        return
    endIf

    if ( aiKeyCode == _setOwnershipHotkey )
        Core.SetOwnershipToggling()

        return
    endIf
endEvent

function Initialize()
    _setOwnershipHotkey = 0

    _optionSetOwnership       = 0
    _optionSetOwnershipHotkey = 0
endFunction

function UpdateSetOwnershipHotkey( int aiKeyCode )
    if ( _setOwnershipHotkey != 0 )
        UnregisterForKey( _setOwnershipHotkey )
    endIf

    _setOwnershipHotkey = aiKeyCode

    if ( _setOwnershipHotkey != 0 )
        RegisterForKey( _setOwnershipHotkey )
    endIf
endFunction