scriptName ck_TTF_SCPT_SetOwnershipMcm extends SKI_ConfigBase

ck_TTF_SCPT_Core Property Core Auto

bool Property IsMcmInitialized Auto

int _showSetOwnershipInfoHotkey
int _setOwnershipStopHotkey
int _setOwnershipRunExcludingFavoritesHotkey
int _setOwnershipRunIncludingFavoritesHotkey
int _toggleExcludedStackHotkey

int _optionShowSetOwnershipInfo
int _optionShowSetOwnershipInfoHotkey
int _optionSetOwnershipStop
int _optionSetOwnershipStopHotkey
int _optionSetOwnershipRunExcludingFavorites
int _optionSetOwnershipRunExcludingFavoritesHotkey
int _optionSetOwnershipRunIncludingFavorites
int _optionSetOwnershipRunIncludingFavoritesHotkey
int _optionToggleExcludedStackHotkey

event OnConfigInit()
    ModName = Core.ModName

    Initialize()
    InitializePersistables()

    if ( _showSetOwnershipInfoHotkey != 0 )
        RegisterForKey( _showSetOwnershipInfoHotkey )
    endIf

    if ( _setOwnershipStopHotkey != 0 )
        RegisterForKey( _setOwnershipStopHotkey )
    endIf

    if ( _setOwnershipRunExcludingFavoritesHotkey != 0 )
        RegisterForKey( _setOwnershipRunExcludingFavoritesHotkey )
    endIf

    if ( _setOwnershipRunIncludingFavoritesHotkey != 0 )
        RegisterForKey( _setOwnershipRunIncludingFavoritesHotkey )
    endIf

    if ( _toggleExcludedStackHotkey != 0 )
        RegisterForKey( _toggleExcludedStackHotkey )
    endIf
endEvent

event OnGameReload()
    parent.OnGameReload()

    RegisterForMenu( "InventoryMenu" )
endEvent

event OnMenuOpen( string asMenuName )
    if ( asMenuName == "InventoryMenu" )
        ShowExclusionHotkey()
    endIf
endEvent

event OnPageReset( string asPage )
    SetCursorFillMode( TOP_TO_BOTTOM )

    AddHeaderOption( "Inventory" )

    _optionShowSetOwnershipInfo       = AddTextOption( "Show Setting Ownership Info", "Show" )
    _optionShowSetOwnershipInfoHotkey = AddKeyMapOption( "Hotkey", _showSetOwnershipInfoHotkey )

    _optionSetOwnershipStop       = AddTextOption( "Stop Setting Ownership", "Stop" )
    _optionSetOwnershipStopHotkey = AddKeyMapOption( "Hotkey", _setOwnershipStopHotkey )

    _optionSetOwnershipRunExcludingFavorites       = AddTextOption( "Set Ownership (Excluding Favorites)", "Run" )
    _optionSetOwnershipRunExcludingFavoritesHotkey = AddKeyMapOption( "Hotkey", _setOwnershipRunExcludingFavoritesHotkey )

    _optionSetOwnershipRunIncludingFavorites       = AddTextOption( "Set Ownership (Including Favorites)", "Run" )
    _optionSetOwnershipRunIncludingFavoritesHotkey = AddKeyMapOption( "Hotkey", _setOwnershipRunIncludingFavoritesHotkey )

    AddHeaderOption( "Toggle Exclusion" )
    _optionToggleExcludedStackHotkey = AddKeyMapOption( "Hotkey", _toggleExcludedStackHotkey )
endEvent

event OnOptionSelect( int aiOption )
    if ( aiOption == _optionShowSetOwnershipInfo )
        Core.ShowCurrentIterationDataMessageBox()

        return
    endIf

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
    if ( aiOption == _optionShowSetOwnershipInfoHotkey )
        UpdateShowSetOwnershipInfoHotkey( aiKeyCode )

        return
    endIf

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

    if ( aiOption == _optionToggleExcludedStackHotkey )
        UpdateToggleExcludedStackHotkey( aiKeyCode )

        return
    endIf
endEvent

event OnKeyDown( int aiKeyCode )
    if ( aiKeyCode == _toggleExcludedStackHotkey )
        Form selectedStack = GetSelectedInventoryStack()

        if ( selectedStack != none )
            Core.ToggleExcludedStack( selectedStack )
        endIf

        return
    endIf

    if ( Core.IsInMenuMode() == true )
        return
    endIf

    if ( aiKeyCode == _showSetOwnershipInfoHotkey )
        Core.ShowCurrentIterationDataMessageBox()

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
    _optionShowSetOwnershipInfo                    = 0
    _optionShowSetOwnershipInfoHotkey              = 0
    _optionSetOwnershipStop                        = 0
    _optionSetOwnershipStopHotkey                  = 0
    _optionSetOwnershipRunExcludingFavorites       = 0
    _optionSetOwnershipRunExcludingFavoritesHotkey = 0
    _optionSetOwnershipRunIncludingFavorites       = 0
    _optionSetOwnershipRunIncludingFavoritesHotkey = 0
    _optionToggleExcludedStackHotkey               = 0
endFunction

function InitializePersistables()
    if ( IsMcmInitialized == false )
        _showSetOwnershipInfoHotkey              = 26
        _setOwnershipStopHotkey                  = 27
        _setOwnershipRunExcludingFavoritesHotkey = 43
        _setOwnershipRunIncludingFavoritesHotkey = 40
        _toggleExcludedStackHotkey               = 211

        IsMcmInitialized = true
    endIf
endFunction

function UpdateShowSetOwnershipInfoHotkey( int aiKeyCode )
    if ( _showSetOwnershipInfoHotkey != 0 )
        UnregisterForKey( _showSetOwnershipInfoHotkey )
    endIf

    _showSetOwnershipInfoHotkey = aiKeyCode

    if ( _showSetOwnershipInfoHotkey != 0 )
        RegisterForKey( _showSetOwnershipInfoHotkey )
    endIf

    SetKeyMapOptionValue( _optionShowSetOwnershipInfoHotkey, _showSetOwnershipInfoHotkey )
endFunction

function UpdateSetOwnershipStopHotkey( int aiKeyCode )
    if ( _setOwnershipStopHotkey != 0 )
        UnregisterForKey( _setOwnershipStopHotkey )
    endIf

    _setOwnershipStopHotkey = aiKeyCode

    if ( _setOwnershipStopHotkey != 0 )
        RegisterForKey( _setOwnershipStopHotkey )
    endIf

    SetKeyMapOptionValue( _optionSetOwnershipStopHotkey, _setOwnershipStopHotkey )
endFunction

function UpdateSetOwnershipRunExcludingFavoritesHotkey( int aiKeyCode )
    if ( _setOwnershipRunExcludingFavoritesHotkey != 0 )
        UnregisterForKey( _setOwnershipRunExcludingFavoritesHotkey )
    endIf

    _setOwnershipRunExcludingFavoritesHotkey = aiKeyCode

    if ( _setOwnershipRunExcludingFavoritesHotkey != 0 )
        RegisterForKey( _setOwnershipRunExcludingFavoritesHotkey )
    endIf

    SetKeyMapOptionValue( _optionSetOwnershipRunExcludingFavoritesHotkey, _setOwnershipRunExcludingFavoritesHotkey )
endFunction

function UpdateSetOwnershipRunIncludingFavoritesHotkey( int aiKeyCode )
    if ( _setOwnershipRunIncludingFavoritesHotkey != 0 )
        UnregisterForKey( _setOwnershipRunIncludingFavoritesHotkey )
    endIf

    _setOwnershipRunIncludingFavoritesHotkey = aiKeyCode

    if ( _setOwnershipRunIncludingFavoritesHotkey != 0 )
        RegisterForKey( _setOwnershipRunIncludingFavoritesHotkey )
    endIf

    SetKeyMapOptionValue( _optionSetOwnershipRunIncludingFavoritesHotkey, _setOwnershipRunIncludingFavoritesHotkey )
endFunction

function UpdateToggleExcludedStackHotkey( int aiKeyCode )
    if ( _toggleExcludedStackHotkey != 0 )
        UnregisterForKey( _toggleExcludedStackHotkey )
    endIf

    _toggleExcludedStackHotkey = aiKeyCode

    if ( _toggleExcludedStackHotkey != 0 )
        RegisterForKey( _toggleExcludedStackHotkey )
    endIf

    SetKeyMapOptionValue( _optionToggleExcludedStackHotkey, _toggleExcludedStackHotkey )
endFunction

function ShowExclusionHotkey()
    if ( _toggleExcludedStackHotkey <= 0 || UI.IsMenuOpen( "InventoryMenu" ) == false )
        return
    endIf

    string menuName  = "InventoryMenu"
    string panelPath = "_root.Menu_mc.bottomBar.buttonPanel"
    string fieldPath = panelPath + ".ckTTFHotkey"

    int callback = UICallback.Create( menuName, panelPath + ".createTextField" )

    if ( callback == 0 )
        return
    endIf

    UICallback.PushString( callback, "ckTTFHotkey" )
    UICallback.PushInt( callback, 10000 )
    UICallback.PushFloat( \
        callback, \
        UI.GetFloat( menuName, panelPath + "._width" ) + 16.0 \
    )
    UICallback.PushFloat( callback, 0.0 )
    UICallback.PushFloat( callback, 300.0 )
    UICallback.PushFloat( callback, 32.0 )

    if ( UICallback.Send( callback ) == false )
        return
    endIf

    string keyName = _toggleExcludedStackHotkey as string

    if ( _toggleExcludedStackHotkey == 211 )
        keyName = "DEL"
    endIf

    UI.SetBool( menuName, fieldPath + ".selectable", false )
    UI.SetInt( menuName, fieldPath + ".textColor", 16777215 )
    UI.SetBool( menuName, fieldPath + ".html", true )
    UI.SetString( menuName, fieldPath + ".htmlText", "<font face='$EverywhereFont' size='20' color='#FFFFFF'>[" + keyName + "] Toggle Exclusion</font>" )
endFunction

Form function GetSelectedInventoryStack()
    if ( UI.IsMenuOpen( "InventoryMenu" ) == false )
        return none
    endIf

    int formId = UI.GetInt( "InventoryMenu", "_root.Menu_mc.inventoryLists.itemList.selectedEntry.formId" )

    if ( formId == 0 )
        return none
    endIf

    return Game.GetFormEx( formId )
endFunction