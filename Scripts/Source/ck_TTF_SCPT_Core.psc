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

bool function IsInContainerMode()
    return Utility.IsInMenuMode() == true || UI.IsMenuOpen( "Console" ) == true
endFunction

string function GetScriptStartNotificationPostfix( bool excludeFavorites )
    if ( excludeFavorites == false )
        return "including"
    endIf

    return "excluding"
endFunction

string function GetResultMessageBoxPrefix()
    if ( _isSetOwnershipStopping == true )
        return "Stopped but owned"
    endIf

    return "Owned"
endFunction

string function GetResultMessageBoxPostfix( int aiOwnedAmount )
    if ( aiOwnedAmount == 1 )
        return "item"
    endIf

    return "items"
endFunction

function WaitUnderCertainConditions()
    bool conditionsAreMet = true
    while ( conditionsAreMet == true )
        Utility.Wait( 0.1 )
        conditionsAreMet = IsInContainerMode() == true && _isSetOwnershipStopping == false
    endWhile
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
    Debug.Notification( "Stopping setting ownership." )
endFunction

function SetOwnershipRun( bool excludeFavorites )
    if ( _isSetOwnershipRunning == true )
        Debug.MessageBox( "The script is already running." )

        return
    endIf

    _isSetOwnershipStopping = false

    string scriptStartNotificationPostfix = GetScriptStartNotificationPostfix( excludeFavorites )
    Debug.Notification( "Running setting ownership (" + scriptStartNotificationPostfix + " favorites)." )

    _isSetOwnershipRunning = true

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

        ownedAmount        += ProcessContainerItemStack( excludeFavorites, playerContainer, containerItemIndex, excludedItemNames )
        containerItemIndex -= 1
    endWhile

    string resultMessageBoxPrefix  = GetResultMessageBoxPrefix()
    string resultMessageBoxPostfix = GetResultMessageBoxPostfix( ownedAmount )

    Debug.MessageBox( resultMessageBoxPrefix + " " + ownedAmount + " " + resultMessageBoxPostfix + "." )
    _isSetOwnershipStopping = false
    _isSetOwnershipRunning = false
endFunction

int function ProcessContainerItemStack( bool excludeFavorites, ObjectReference akContainer, int aiContainerItemIndex, string[] aaExcludedItemNames )
    Form containerItem = akContainer.GetNthForm( aiContainerItemIndex )
    if ( containerItem == none )
        return 0
    endIf

    if ( excludeFavorites == true && Game.IsObjectFavorited( containerItem ) == true )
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