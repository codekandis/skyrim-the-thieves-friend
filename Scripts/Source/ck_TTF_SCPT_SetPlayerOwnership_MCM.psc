scriptName ck_TTF_SCPT_SetPlayerOwnership_MCM extends SKI_ConfigBase

import UI

string ck_TTF_VAR_modName = "The Thieve's Friend"

bool ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning
bool ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping

int ck_TTF_VAR_setPlayerOwnershipHotkey
string[] ck_TTF_VAR_excludedItemNames

int ck_TTF_OPT_setPlayerOwnership
int ck_TTF_OPT_setPlayerOwnershipHotkey

event OnInit()
    ck_TTF_FN_InitializeOnce()
endEvent

event OnPlayerLoadGame()
    ck_TTF_FN_InitializeEverytime()
endEvent

event OnConfigInit()
    ModName = ck_TTF_VAR_modName

    if ( ck_TTF_VAR_setPlayerOwnershipHotkey != 0 )
        RegisterForKey( ck_TTF_VAR_setPlayerOwnershipHotkey )
    endIf
endEvent

event OnPageReset( string asPage )
    SetCursorFillMode( TOP_TO_BOTTOM )

    AddHeaderOption( "Inventory" )

    if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning == true )
        ck_TTF_OPT_setPlayerOwnership = AddTextOption( "Set Player Ownership", "Stop" )
    else
        ck_TTF_OPT_setPlayerOwnership = AddTextOption( "Set Player Ownership", "Run" )
    endIf
    ck_TTF_OPT_setPlayerOwnershipHotkey = AddKeyMapOption( "Hotkey", ck_TTF_VAR_setPlayerOwnershipHotkey )
endEvent

event OnOptionSelect( int aiOption )
    if ( aiOption == ck_TTF_OPT_setPlayerOwnership )
        if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning == true )
            ck_TTF_FN_SetPlayerOwnershipOfPlayerInventoryStop()
        else
            ck_TTF_FN_SetPlayerOwnershipOfPlayerInventoryRun()
        endIf

        return
    endIf
endEvent

event OnOptionKeyMapChange( int aiOption, int aiKeyCode, string asConflictControl, string asConflictName )
    if ( aiOption == ck_TTF_OPT_setPlayerOwnershipHotkey )
        ck_TTF_FN_UpdateSetPlayerOwnershipHotkey( aiKeyCode )

        return
    endIf
endEvent

event OnKeyDown( int aiKeyCode )
    if ( true == Utility.IsInMenuMode() || true == UI.IsMenuOpen("Console") )
        return
    endIf

    if ( aiKeyCode == ck_TTF_VAR_setPlayerOwnershipHotkey )
        if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning == true )
            ck_TTF_FN_SetPlayerOwnershipOfPlayerInventoryStop()
        else
            ck_TTF_FN_SetPlayerOwnershipOfPlayerInventoryRun()
        endIf

        return
    endIf
endEvent

function ck_TTF_FN_InitializeOnce()
    ck_TTF_VAR_setPlayerOwnershipHotkey                      = 0
    ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning  = false
    ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping = false

    ck_TTF_OPT_setPlayerOwnership       = 0
    ck_TTF_OPT_setPlayerOwnershipHotkey = 0
endFunction

function ck_TTF_FN_InitializeEverytime()
    ck_TTF_VAR_excludedItemNames      = new string[ 7 ]
    ck_TTF_VAR_excludedItemNames[ 0 ] = "Septim"
    ck_TTF_VAR_excludedItemNames[ 1 ] = "Blue Luminous Wheat"
    ck_TTF_VAR_excludedItemNames[ 2 ] = "Glowing Red Wheat"
    ck_TTF_VAR_excludedItemNames[ 3 ] = "Off-Color Wheat"
    ck_TTF_VAR_excludedItemNames[ 4 ] = "Orange-Encrusted Wheat"
    ck_TTF_VAR_excludedItemNames[ 5 ] = "Sickly Green Wheat"
    ck_TTF_VAR_excludedItemNames[ 6 ] = "White Molded Wheat"
endFunction

function ck_TTF_FN_UpdateSetPlayerOwnershipHotkey( int aiKeyCode )
    if ( ck_TTF_VAR_setPlayerOwnershipHotkey != 0 )
        UnregisterForKey( ck_TTF_VAR_setPlayerOwnershipHotkey )
    endIf

    ck_TTF_VAR_setPlayerOwnershipHotkey = aiKeyCode

    if ( ck_TTF_VAR_setPlayerOwnershipHotkey != 0 )
        RegisterForKey( ck_TTF_VAR_setPlayerOwnershipHotkey )
    endIf
endFunction

bool function ck_TTF_FN_IsItemNameExcluded( string asItemName )
    Debug.Notification( "e: " + asItemName )
    int n = 0
    Debug.Notification( "n: " + n )
    Debug.Notification( "l: " + ck_TTF_VAR_excludedItemNames.Length )
    Debug.Notification( "w: " + ( n < ck_TTF_VAR_excludedItemNames.Length ) )
    while ( n < ck_TTF_VAR_excludedItemNames.Length )
        Debug.Notification( "e[n]: " + ck_TTF_VAR_excludedItemNames[ n ] )
        Debug.Notification( "i: " + ( ck_TTF_VAR_excludedItemNames[ n ] == asItemName ) )
        if ( ck_TTF_VAR_excludedItemNames[ n ] == asItemName )
            return true
        endIf

        n += 1
    endWhile

    return false
endFunction

string function ck_TTF_FN_GetResultMessageBoxPostfix( int aiOwnedAmount )
    if ( aiOwnedAmount == 1 )
        return " item"
    else
        return " items"
    endIf
endFunction

function ck_TTF_FN_WaitUnderCertainConditions()
    bool conditionsAreMet = true
    while ( conditionsAreMet == true )
        conditionsAreMet = Utility.IsInMenuMode() == true || UI.IsMenuOpen( "Console" ) == true
    endWhile
endFunction

function ck_TTF_FN_SetPlayerOwnershipOfPlayerInventoryRun()
    if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning == true )
        Debug.MessageBox( "The script is already running." )

        return
    endIf

    ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning = true
    ck_TTF_FN_SetPlayerOwnershipInContainer( Game.GetPlayer() )
    ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning = false
endFunction

function ck_TTF_FN_SetPlayerOwnershipOfPlayerInventoryStop()
    if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryRunning == false )
        Debug.MessageBox( "The script is not running." )

        return
    endIf

    if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping == true )
        Debug.MessageBox( "The script is already stopping." )

        return
    endIf

    ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping = true
    Debug.Notification( "Stopping setting player ownership." )
endFunction

function ck_TTF_FN_SetPlayerOwnershipInContainer( ObjectReference akContainer )
    if ( akContainer == none )
        return
    endIf

    Debug.Notification( "Running setting player ownership." )

    int ownedAmount = 0

    int firstProcessedItemIndex = akContainer.GetNumItems() - 1
    int containerItemIndex      = firstProcessedItemIndex
    while ( containerItemIndex >= 0 && ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping == false )
        bool isFirstProcessedItem        = containerItemIndex == firstProcessedItemIndex
        bool isDivisibleWithoutRemainder = ( containerItemIndex + 1 ) - ( containerItemIndex + 1 ) / 10  * 10 == 0
        if ( isFirstProcessedItem == true || isDivisibleWithoutRemainder == true )
            Debug.Notification( "Remaining items: " + ( containerItemIndex + 1 ) )
        endIf

        ownedAmount       += ck_TTF_FN_ProcessContainerItemStack( akContainer, containerItemIndex )
        containerItemIndex -= 1
    endWhile

    string messageBoxPostfix = ck_TTF_FN_GetResultMessageBoxPostfix( ownedAmount )

    if ( ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping == true )
        ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping = false

        Debug.MessageBox( "Stopped but owned " + ownedAmount + " " + messageBoxPostfix + "." )

        return
    endIf

    Debug.MessageBox( "Owned " + ownedAmount + " " + messageBoxPostfix + "." )
endFunction

int function ck_TTF_FN_ProcessContainerItemStack( ObjectReference akContainer, int aiContainerItemIndex )
    Form containerItem = akContainer.GetNthForm( aiContainerItemIndex )
    if ( containerItem == none )
        return 0
    endIf

    if ( Game.IsObjectFavorited( containerItem ) == true )
        return 0
    endIf

    string containerItemName = containerItem.GetName()

    if ( ck_TTF_FN_IsItemNameExcluded( containerItemName ) == true )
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
    while ( n < containerItemAmount && ck_TTF_VAR_isSetPlayerOwnershipOfPlayerInventoryStopping == false )
        ck_TTF_FN_WaitUnderCertainConditions()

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
        ck_TTF_FN_WaitUnderCertainConditions()

        ObjectReference droppedReference = droppedReferences[ processedAmount ] as ObjectReference

        bool isStolen = ck_TTF_FN_ProcessContainerItem( droppedReference )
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

bool function ck_TTF_FN_ProcessContainerItem( ObjectReference akDroppedReference )
    if ( akDroppedReference == none )
        return false
    endIf

    bool isStolen = akDroppedReference.IsOffLimits()

    if ( isStolen == true )
        akDroppedReference.SetActorOwner( Game.GetPlayer().GetActorBase() )
    endIf

    return isStolen
endFunction