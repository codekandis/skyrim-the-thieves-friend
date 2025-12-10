scriptName ck_TTF_SCPT_SetPlayerOwnership_MCM extends SKI_ConfigBase

import UI

string _modName = "The Thieve's Friend"

bool _isSetPlayerOwnershipOfPlayerInventoryRunning
bool _isSetPlayerOwnershipOfPlayerInventoryStopping

int _setPlayerOwnershipHotkey
string[] _excludedItemNames

int _optionSetPlayerOwnership
int _optionSetPlayerOwnershipHotkey

event OnInit()
    InitializeOnce()
endEvent

event OnPlayerLoadGame()
    InitializeEverytime()
endEvent

event OnConfigInit()
    ModName = _modName

    if ( _setPlayerOwnershipHotkey != 0 )
        RegisterForKey( _setPlayerOwnershipHotkey )
    endIf
endEvent

event OnPageReset( string asPage )
    SetCursorFillMode( TOP_TO_BOTTOM )

    AddHeaderOption( "Inventory" )

    if ( _isSetPlayerOwnershipOfPlayerInventoryRunning == true )
        _optionSetPlayerOwnership = AddTextOption( "Set Player Ownership", "Stop" )
    else
        _optionSetPlayerOwnership = AddTextOption( "Set Player Ownership", "Run" )
    endIf
    _optionSetPlayerOwnershipHotkey = AddKeyMapOption( "Hotkey", _setPlayerOwnershipHotkey )
endEvent

event OnOptionSelect( int aiOption )
    if ( aiOption == _optionSetPlayerOwnership )
        if ( _isSetPlayerOwnershipOfPlayerInventoryRunning == true )
            SetPlayerOwnershipOfPlayerInventoryStop()
        else
            SetPlayerOwnershipOfPlayerInventoryRun()
        endIf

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
    if ( true == Utility.IsInMenuMode() || true == UI.IsMenuOpen("Console") )
        return
    endIf

    if ( aiKeyCode == _setPlayerOwnershipHotkey )
        if ( _isSetPlayerOwnershipOfPlayerInventoryRunning == true )
            SetPlayerOwnershipOfPlayerInventoryStop()
        else
            SetPlayerOwnershipOfPlayerInventoryRun()
        endIf

        return
    endIf
endEvent

function InitializeOnce()
    _setPlayerOwnershipHotkey                      = 0
    _isSetPlayerOwnershipOfPlayerInventoryRunning  = false
    _isSetPlayerOwnershipOfPlayerInventoryStopping = false

    _optionSetPlayerOwnership       = 0
    _optionSetPlayerOwnershipHotkey = 0
endFunction

function InitializeEverytime()
    _excludedItemNames      = new string[ 7 ]
    _excludedItemNames[ 0 ] = "Septim"
    _excludedItemNames[ 1 ] = "Blue Luminous Wheat"
    _excludedItemNames[ 2 ] = "Glowing Red Wheat"
    _excludedItemNames[ 3 ] = "Off-Color Wheat"
    _excludedItemNames[ 4 ] = "Orange-Encrusted Wheat"
    _excludedItemNames[ 5 ] = "Sickly Green Wheat"
    _excludedItemNames[ 6 ] = "White Molded Wheat"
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

bool function IsItemNameExcluded( string asItemName )
    Debug.Notification( "e: " + asItemName )
    int n = 0
    Debug.Notification( "n: " + n )
    Debug.Notification( "l: " + _excludedItemNames.Length )
    Debug.Notification( "w: " + ( n < _excludedItemNames.Length ) )
    while ( n < _excludedItemNames.Length )
        Debug.Notification( "e[n]: " + _excludedItemNames[ n ] )
        Debug.Notification( "i: " + ( _excludedItemNames[ n ] == asItemName ) )
        if ( _excludedItemNames[ n ] == asItemName )
            return true
        endIf

        n += 1
    endWhile

    return false
endFunction

string function GetResultMessageBoxPostfix( int aiOwnedAmount )
    if ( aiOwnedAmount == 1 )
        return " item"
    else
        return " items"
    endIf
endFunction

function WaitUnderCertainConditions()
    bool conditionsAreMet = true
    while ( conditionsAreMet == true )
        conditionsAreMet = Utility.IsInMenuMode() == true || UI.IsMenuOpen( "Console" ) == true
    endWhile
endFunction

function SetPlayerOwnershipOfPlayerInventoryRun()
    if ( _isSetPlayerOwnershipOfPlayerInventoryRunning == true )
        Debug.MessageBox( "The script is already running." )

        return
    endIf

    _isSetPlayerOwnershipOfPlayerInventoryRunning = true
    SetPlayerOwnershipInContainer( Game.GetPlayer() )
    _isSetPlayerOwnershipOfPlayerInventoryRunning = false
endFunction

function SetPlayerOwnershipOfPlayerInventoryStop()
    if ( _isSetPlayerOwnershipOfPlayerInventoryRunning == false )
        Debug.MessageBox( "The script is not running." )

        return
    endIf

    if ( _isSetPlayerOwnershipOfPlayerInventoryStopping == true )
        Debug.MessageBox( "The script is already stopping." )

        return
    endIf

    _isSetPlayerOwnershipOfPlayerInventoryStopping = true
    Debug.Notification( "Stopping setting player ownership." )
endFunction

function SetPlayerOwnershipInContainer( ObjectReference akContainer )
    if ( akContainer == none )
        return
    endIf

    Debug.Notification( "Running setting player ownership." )

    int ownedAmount = 0

    int firstProcessedItemIndex = akContainer.GetNumItems() - 1
    int containerItemIndex      = firstProcessedItemIndex
    while ( containerItemIndex >= 0 && _isSetPlayerOwnershipOfPlayerInventoryStopping == false )
        bool isFirstProcessedItem        = containerItemIndex == firstProcessedItemIndex
        bool isDivisibleWithoutRemainder = ( containerItemIndex + 1 ) - ( containerItemIndex + 1 ) / 10  * 10 == 0
        if ( isFirstProcessedItem == true || isDivisibleWithoutRemainder == true )
            Debug.Notification( "Remaining items: " + ( containerItemIndex + 1 ) )
        endIf

        ownedAmount       += ProcessContainerItemStack( akContainer, containerItemIndex )
        containerItemIndex -= 1
    endWhile

    string messageBoxPostfix = GetResultMessageBoxPostfix( ownedAmount )

    if ( _isSetPlayerOwnershipOfPlayerInventoryStopping == true )
        _isSetPlayerOwnershipOfPlayerInventoryStopping = false

        Debug.MessageBox( "Stopped but owned " + ownedAmount + " " + messageBoxPostfix + "." )

        return
    endIf

    Debug.MessageBox( "Owned " + ownedAmount + " " + messageBoxPostfix + "." )
endFunction

int function ProcessContainerItemStack( ObjectReference akContainer, int aiContainerItemIndex )
    Form containerItem = akContainer.GetNthForm( aiContainerItemIndex )
    if ( containerItem == none )
        return 0
    endIf

    if ( Game.IsObjectFavorited( containerItem ) == true )
        return 0
    endIf

    string containerItemName = containerItem.GetName()

    if ( IsItemNameExcluded( containerItemName ) == true )
        Debug.Notification( "Skipping: " + containerItemName)

        return 0
    endIf

    int containerItemAmount = akContainer.GetItemCount( containerItem )
    if ( containerItemAmount == 0 )
        return 0
    endIf

    Form[] droppedReferences = Utility.CreateFormArray( containerItemAmount, none )
    int droppedAmount        = 0

    int n = 0
    while ( n < containerItemAmount && _isSetPlayerOwnershipOfPlayerInventoryStopping == false )
        WaitUnderCertainConditions()

        ObjectReference droppedReference = akContainer.DropObject( containerItem, 1 )
        if ( droppedReference != none )
            droppedReference.DisableNoWait()

            droppedReferences[ droppedAmount ]  = droppedReference
            droppedAmount                      += 1
        endIf

        n += 1
    endWhile

    int stolenAmount = 0

    int processedAmount = 0
    while ( processedAmount < droppedAmount )
        WaitUnderCertainConditions()

        ObjectReference droppedReference = droppedReferences[ processedAmount ] as ObjectReference

        bool isStolen = ProcessContainerItem( droppedReference )
        Game.GetPlayer().AddItem( droppedReference, 1, true )
        droppedReference.EnableNoWait()

        if ( isStolen == true )
            stolenAmount += 1
        endIf

        processedAmount += 1
    endWhile

    if ( stolenAmount == 0 )
        return 0
    endIf

    return stolenAmount
endFunction

bool function ProcessContainerItem( ObjectReference akDroppedReference )
    if ( akDroppedReference == none )
        return false
    endIf

    bool isStolen = akDroppedReference.IsOffLimits()

    if ( isStolen == true )
        akDroppedReference.SetActorOwner( Game.GetPlayer().GetActorBase() )
    endIf

    return isStolen
endFunction