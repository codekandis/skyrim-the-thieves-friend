scriptName ck_TTF_SCPT_Core extends Quest

string Property ModName
    string function Get()
        return "The Thieve's Friend"
    endFunction
endProperty

bool _isSetOwnershipRunning
bool Property IsSetOwnershipRunning
    bool function Get()
        return _isSetOwnershipRunning
    endFunction
endProperty

bool _isSetOwnershipStopping
bool Property IsSetOwnershipStopping
    bool function Get()
        return _isSetOwnershipStopping
    endFunction
endProperty

event OnInit()
    Initialize()
endEvent

function Initialize()
    _isSetOwnershipRunning  = false
    _isSetOwnershipStopping = false
endFunction

string[] function GetExcludedItemNames()
    string[] excludedItemNames = new string[ 7 ]
    excludedItemNames[ 0 ]     = "Septim"
    excludedItemNames[ 1 ]     = "Blue Luminous Wheat"
    excludedItemNames[ 2 ]     = "Glowing Red Wheat"
    excludedItemNames[ 3 ]     = "Off-Color Wheat"
    excludedItemNames[ 4 ]     = "Orange-Encrusted Wheat"
    excludedItemNames[ 5 ]     = "Sickly Green Wheat"
    excludedItemNames[ 6 ]     = "White Molded Wheat"

    return excludedItemNames
endFunction

bool function IsInStringArray( string[] aaArray, string asElement )
    int n = 0
    while ( n < aaArray.Length )
        if ( aaArray[ n ] == asElement )
            return true
        endIf

        n += 1
    endWhile

    return false
endFunction

string function GetResultMessageBoxPostfix( int aiOwnedAmount )
    if ( aiOwnedAmount == 1 )
        return "item"
    else
        return "items"
    endIf
endFunction

function WaitUnderCertainConditions()
    bool conditionsAreMet = true
    while ( conditionsAreMet == true )
        conditionsAreMet = Utility.IsInMenuMode() == true || UI.IsMenuOpen( "Console" ) == true
    endWhile
endFunction

function SetOwnershipRun()
    if ( _isSetOwnershipRunning == true )
        Debug.MessageBox( "The script is already running." )

        return
    endIf

    _isSetOwnershipRunning = true
    SetOwnership()
    _isSetOwnershipRunning = false
endFunction

function SetOwnershipStop()
    if ( _isSetOwnershipRunning == false )
        Debug.MessageBox( "The script is not running." )

        return
    endIf

    if ( _isSetOwnershipStopping == true )
        Debug.MessageBox( "The script is already stopping." )

        return
    endIf

    _isSetOwnershipStopping = true
    Debug.Notification( "Stopping setting player ownership." )
endFunction

function SetOwnershipToggling()
    if ( _isSetOwnershipRunning == true )
        SetOwnershipStop()
    else
        SetOwnershipRun()
    endIf
endFunction

function SetOwnership()
    Debug.Notification( "Running setting player ownership." )

    ObjectReference playerContainer = Game.GetPlayer()
    int ownedAmount                 = 0
    string[] excludedItemNames      = GetExcludedItemNames()

    int firstProcessedItemIndex = playerContainer.GetNumItems() - 1
    int containerItemIndex      = firstProcessedItemIndex
    while ( containerItemIndex >= 0 && _isSetOwnershipStopping == false )
        bool isFirstProcessedItem        = containerItemIndex == firstProcessedItemIndex
        bool isDivisibleWithoutRemainder = ( containerItemIndex + 1 ) - ( containerItemIndex + 1 ) / 10  * 10 == 0
        if ( isFirstProcessedItem == true || isDivisibleWithoutRemainder == true )
            Debug.Notification( "Remaining items: " + ( containerItemIndex + 1 ) )
        endIf

        ownedAmount        += ProcessContainerItemStack( playerContainer, containerItemIndex, excludedItemNames )
        containerItemIndex -= 1
    endWhile

    string messageBoxPostfix = GetResultMessageBoxPostfix( ownedAmount )

    if ( _isSetOwnershipStopping == true )
        _isSetOwnershipStopping = false

        Debug.MessageBox( "Stopped but owned " + ownedAmount + " " + messageBoxPostfix + "." )

        return
    endIf

    Debug.MessageBox( "Owned " + ownedAmount + " " + messageBoxPostfix + "." )
endFunction

int function ProcessContainerItemStack( ObjectReference akContainer, int aiContainerItemIndex, string[] aaExcludedItemNames )
    Form containerItem = akContainer.GetNthForm( aiContainerItemIndex )
    if ( containerItem == none )
        return 0
    endIf

    if ( Game.IsObjectFavorited( containerItem ) == true )
        return 0
    endIf

    string containerItemName = containerItem.GetName()

    if ( IsInStringArray( aaExcludedItemNames, containerItemName ) == true )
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
    while ( n < containerItemAmount && _isSetOwnershipStopping == false )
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