scriptName ck_TTF_SCPT_SetOwnershipMcm extends SKI_ConfigBase

ck_TTF_SCPT_Core Property Core Auto

bool Property IsMcmInitialized Auto

int _setOwnershipStopHotkey
int _setOwnershipRunExcludingFavoritesHotkey
int _setOwnershipRunIncludingFavoritesHotkey

int _optionSetOwnershipStop
int _optionSetOwnershipStopHotkey
int _optionSetOwnershipRunExcludingFavorites
int _optionSetOwnershipRunExcludingFavoritesHotkey
int _optionSetOwnershipRunIncludingFavorites
int _optionSetOwnershipRunIncludingFavoritesHotkey

event OnConfigInit()
    ModName = Core.ModName

    Initialize()
    InitializePersistables()

    if ( _setOwnershipStopHotkey != 0 )
        RegisterForKey( _setOwnershipStopHotkey )
    endIf

    if ( _setOwnershipRunExcludingFavoritesHotkey != 0 )
        RegisterForKey( _setOwnershipRunExcludingFavoritesHotkey )
    endIf

    if ( _setOwnershipRunIncludingFavoritesHotkey != 0 )
        RegisterForKey( _setOwnershipRunIncludingFavoritesHotkey )
    endIf
endEvent

event OnPageReset( string asPage )
    SetCursorFillMode( TOP_TO_BOTTOM )

    AddHeaderOption( "Inventory" )

    _optionSetOwnershipStop       = AddTextOption( "Stop Setting Ownership", "Stop" )
    _optionSetOwnershipStopHotkey = AddKeyMapOption( "Hotkey", _setOwnershipStopHotkey )

    _optionSetOwnershipRunExcludingFavorites       = AddTextOption( "Set Ownership (Excluding Favorites)", "Run" )
    _optionSetOwnershipRunExcludingFavoritesHotkey = AddKeyMapOption( "Hotkey", _setOwnershipRunExcludingFavoritesHotkey )

    _optionSetOwnershipRunIncludingFavorites       = AddTextOption( "Set Ownership (Including Favorites)", "Run" )
    _optionSetOwnershipRunIncludingFavoritesHotkey = AddKeyMapOption( "Hotkey", _setOwnershipRunIncludingFavoritesHotkey )
endEvent

event OnOptionSelect( int aiOption )
    if ( aiOption == _optionSetOwnershipStop )
        Core.SetOwnershipStop()

        return
    endIf

    if ( aiOption == _optionSetOwnershipRunExcludingFavorites )
        Core.SetOwnershipRun( true )

        return
    endIf

    if ( aiOption == _optionSetOwnershipRunIncludingFavorites )
        Core.SetOwnershipRun( false )

        return
    endIf
endEvent

event OnOptionKeyMapChange( int aiOption, int aiKeyCode, string asConflictControl, string asConflictName )
    if ( aiOption == _optionSetOwnershipStopHotkey )
        UpdateSetOwnershipStopHotkey( aiKeyCode )

        return
    endIf

    if ( aiOption == _optionSetOwnershipRunExcludingFavoritesHotkey )
        UpdateSetOwnershipRunExcludingFavoritesHotkey( aiKeyCode )

        return
    endIf

    if ( aiOption == _optionSetOwnershipRunIncludingFavoritesHotkey )
        UpdateSetOwnershipRunIncludingFavoritesHotkey( aiKeyCode )

        return
    endIf
endEvent

event OnKeyDown( int aiKeyCode )
    if ( Core.IsInContainerMode() == true )
        return
    endIf

    if ( aiKeyCode == _setOwnershipStopHotkey )
        Core.SetOwnershipStop()

        return
    endIf

    if ( aiKeyCode == _setOwnershipRunExcludingFavoritesHotkey )
        Core.SetOwnershipRun( true )

        return
    endIf

    if ( aiKeyCode == _setOwnershipRunIncludingFavoritesHotkey )
        Core.SetOwnershipRun( false )

        return
    endIf
endEvent

function Initialize()
    _optionSetOwnershipStop                        = 0
    _optionSetOwnershipStopHotkey                  = 0
    _optionSetOwnershipRunExcludingFavorites       = 0
    _optionSetOwnershipRunExcludingFavoritesHotkey = 0
    _optionSetOwnershipRunIncludingFavorites       = 0
    _optionSetOwnershipRunIncludingFavoritesHotkey = 0
endFunction

function InitializePersistables()
    if ( IsMcmInitialized == false )
        _setOwnershipStopHotkey                  = 27
        _setOwnershipRunExcludingFavoritesHotkey = 43
        _setOwnershipRunIncludingFavoritesHotkey = 40

        IsMcmInitialized == true
    endIf
endFunction

function UpdateSetOwnershipStopHotkey( int aiKeyCode )
    if ( _setOwnershipStopHotkey != 0 )
        UnregisterForKey( _setOwnershipStopHotkey )
    endIf

    _setOwnershipStopHotkey = aiKeyCode

    if ( _setOwnershipStopHotkey != 0 )
        Debug.MessageBox("st: " +_setOwnershipStopHotkey)
        RegisterForKey( _setOwnershipStopHotkey )
    endIf
endFunction

function UpdateSetOwnershipRunExcludingFavoritesHotkey( int aiKeyCode )
    if ( _setOwnershipRunExcludingFavoritesHotkey != 0 )
        UnregisterForKey( _setOwnershipRunExcludingFavoritesHotkey )
    endIf

    _setOwnershipRunExcludingFavoritesHotkey = aiKeyCode

    if ( _setOwnershipRunExcludingFavoritesHotkey != 0 )
        Debug.MessageBox("ex: " +_setOwnershipRunExcludingFavoritesHotkey)
        RegisterForKey( _setOwnershipRunExcludingFavoritesHotkey )
    endIf
endFunction

function UpdateSetOwnershipRunIncludingFavoritesHotkey( int aiKeyCode )
    if ( _setOwnershipRunIncludingFavoritesHotkey != 0 )
        UnregisterForKey( _setOwnershipRunIncludingFavoritesHotkey )
    endIf

    _setOwnershipRunIncludingFavoritesHotkey = aiKeyCode

    if ( _setOwnershipRunIncludingFavoritesHotkey != 0 )
        Debug.MessageBox("in: " +_setOwnershipRunIncludingFavoritesHotkey)
        RegisterForKey( _setOwnershipRunIncludingFavoritesHotkey )
    endIf
endFunction