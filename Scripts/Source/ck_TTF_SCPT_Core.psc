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

int _currentStackIndex
string _currentStackName
int _currentStackAmount
int _currentStackDroppedAmount
int _currentStackAddedAmount

event OnInit()
    Initialize()
endEvent

function Initialize()
    _isSetOwnershipRunning  = false
    _isSetOwnershipStopping = false

    _currentStackIndex         = -1
    _currentStackName          = ""
    _currentStackAmount        = -1
    _currentStackDroppedAmount = -1
    _currentStackAddedAmount   = -1
endFunction

int function GetExcludedItemNames()
    int excludedItemNames = JArray.object()
    JArray.addStr( excludedItemNames, "Septim" )
    JArray.addStr( excludedItemNames, "Meridia's Beacon" )
    JArray.addStr( excludedItemNames, "Blue Luminous Wheat" )
    JArray.addStr( excludedItemNames, "Glowing Red Wheat" )
    JArray.addStr( excludedItemNames, "Off-Color Wheat" )
    JArray.addStr( excludedItemNames, "Orange-Encrusted Wheat" )
    JArray.addStr( excludedItemNames, "Sickly Green Wheat" )
    JArray.addStr( excludedItemNames, "White Molded Wheat" )

    return excludedItemNames
endFunction

bool function IsInExludedItemNames( int aiExcludedItemNames, string asElement )
    int n                       = 0
    int excludedItemsNamesCount = JArray.count( aiExcludedItemNames )
    while ( n < excludedItemsNamesCount )
        if ( JArray.getStr( aiExcludedItemNames, n ) == asElement )
            return true
        endIf

        n += 1
    endWhile

    return false
endFunction

bool function IsInContainerMode()
    return Utility.IsInMenuMode() == true || UI.IsMenuOpen( "Console" ) == true
endFunction

string function GetScriptStartNotificationPostfix( bool abExcludeFavorites )
    if ( abExcludeFavorites == false )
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
    bool conditionsAreMet = IsInContainerMode() == true && _isSetOwnershipStopping == false
    while ( conditionsAreMet == true )
        Utility.Wait( 0.01 )

        conditionsAreMet = IsInContainerMode() == true && _isSetOwnershipStopping == false
    endWhile
endFunction

function SetOwnershipStop()
    if ( _isSetOwnershipRunning == false )
        ShowScriptIsNotRunningMessageBox()

        return
    endIf

    if ( _isSetOwnershipStopping == true )
        ShowScriptIsAlreadyStoppingMessageBox()

        return
    endIf

    _isSetOwnershipStopping = true
    ShowStoppingInfo()
endFunction

function SetOwnershipRun( bool abExcludeFavorites )
    if ( _isSetOwnershipRunning == true )
        ShowScriptIsAlreadyRunningMessageBox()

        return
    endIf

    _isSetOwnershipStopping = false
    _isSetOwnershipRunning  = true

    string scriptStartNotificationPostfix = GetScriptStartNotificationPostfix( abExcludeFavorites )
    ShowRunningInfo( scriptStartNotificationPostfix )

    ObjectReference playerContainer = Game.GetPlayer()
    int ownedAmount                 = 0
    int excludedItemNames           = GetExcludedItemNames()

    int notificationDivisor     = 10
    int firstProcessedItemIndex = playerContainer.GetNumItems() - 1
    _currentStackIndex          = firstProcessedItemIndex
    while ( _currentStackIndex >= 0 && _isSetOwnershipStopping == false )
        bool isFirstProcessedItem        = _currentStackIndex == firstProcessedItemIndex
        bool isDivisibleWithoutRemainder = ( _currentStackIndex + 1 ) - ( _currentStackIndex + 1 ) / notificationDivisor  * notificationDivisor == 0
        if ( isFirstProcessedItem == true || isDivisibleWithoutRemainder == true )
            ShowRemainingItemsInfo( _currentStackIndex + 1 )

            Utility.Wait( 0.01 )
        endIf

        ownedAmount        += ProcessContainerItemStack( abExcludeFavorites, playerContainer, _currentStackIndex, excludedItemNames )
        _currentStackIndex -= 1
    endWhile

    _currentStackIndex = -1

    string resultMessageBoxPrefix  = GetResultMessageBoxPrefix()
    string resultMessageBoxPostfix = GetResultMessageBoxPostfix( ownedAmount )

    ShowResultMessageBox( resultMessageBoxPrefix, ownedAmount, resultMessageBoxPostfix )
    _isSetOwnershipStopping = false
    _isSetOwnershipRunning = false
endFunction

int function ProcessContainerItemStack( bool abExcludeFavorites, ObjectReference akContainer, int aiContainerItemIndex, int aiExcludedItemNames )
    Form containerItem = akContainer.GetNthForm( aiContainerItemIndex )
    if ( containerItem == none )
        return 0
    endIf

    _currentStackName = containerItem.GetName()

    bool isFavorite = Game.IsObjectFavorited( containerItem )

    if ( abExcludeFavorites == true && isFavorite == true )
        ShowSkippingInfo()

        return 0
    endIf

    if ( IsInExludedItemNames( aiExcludedItemNames, _currentStackName ) == true )
        ShowSkippingInfo()

        return 0
    endIf

    Actor player = Game.GetPlayer()

    _currentStackAmount = akContainer.GetItemCount( containerItem )
    if ( _currentStackAmount == 0 )
        return 0
    endIf

    Form[] droppedReferences = Utility.CreateFormArray( _currentStackAmount, none )

    _currentStackDroppedAmount = 0
    int currentItemIndex       = 0
    while ( currentItemIndex < _currentStackAmount && _isSetOwnershipStopping == false )
        WaitUnderCertainConditions()

        ObjectReference droppedReference = akContainer.DropObject( containerItem, 1 )
        if ( droppedReference != none )
            droppedReference.DisableNoWait()

            droppedReferences[ _currentStackDroppedAmount ]  = droppedReference
            _currentStackDroppedAmount                      += 1
        endIf

        currentItemIndex += 1
    endWhile

    int stolenAmount = 0

    _currentStackAddedAmount = 0
    while ( _currentStackAddedAmount < _currentStackDroppedAmount )
        WaitUnderCertainConditions()

        ObjectReference droppedReference = droppedReferences[ _currentStackAddedAmount ] as ObjectReference

        bool isStolen = ProcessContainerItem( droppedReference )
        player.AddItem( droppedReference, 1, true )
        droppedReference.EnableNoWait()

        if ( isStolen == true )
            stolenAmount += 1
        endIf

        _currentStackAddedAmount += 1
    endWhile

    if ( abExcludeFavorites == false && isFavorite == true )
        PO3_SKSEFunctions.MarkItemAsFavorite( containerItem )
    endIf

    _currentStackAmount        = -1
    _currentStackName          = ""
    _currentStackDroppedAmount = -1
    _currentStackAddedAmount   = -1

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

function ShowStoppingInfo()
    Debug.Notification( "Stopping setting ownership." )
endFunction

function ShowRunningInfo( string asScriptStartNotificationPostfix )
    Debug.Notification( "Running setting ownership (" + asScriptStartNotificationPostfix + " favorites)." )
endFunction

function ShowRemainingItemsInfo( int aiRemainingItemsAmount )
    Debug.Notification( "Remaining items: " + aiRemainingItemsAmount )
endFunction

function ShowSkippingInfo()
    Debug.Notification( "Skipping: " + _currentStackName )
endFunction

function ShowScriptIsNotRunningMessageBox()
    Debug.MessageBox( "The script is not running." )
endFunction

function ShowScriptIsAlreadyStoppingMessageBox()
    Debug.MessageBox( "The script is already stopping." )
endFunction

function ShowScriptIsAlreadyRunningMessageBox()
    Debug.MessageBox( "The script is already running." )
endFunction

function ShowResultMessageBox( string asResultMessageBoxPrefix, int aiOwnedAmount, string asResultMessageBoxPostfix )
    Debug.MessageBox( asResultMessageBoxPrefix + " " + aiOwnedAmount + " " + asResultMessageBoxPostfix + "." )
endFunction

int function GetCurrentStackData()
    int currentStackData = JArray.object()
    JArray.addInt( currentStackData, _currentStackIndex )
    JArray.addStr( currentStackData, _currentStackName )
    JArray.addInt( currentStackData, _currentStackAmount )
    JArray.addInt( currentStackData, _currentStackDroppedAmount )
    JArray.addInt( currentStackData, _currentStackAddedAmount )

    return currentStackData
endFunction

function ShowCurrentIterationDataMessageBox()
    if ( _isSetOwnershipRunning == false )
        ShowScriptIsNotRunningMessageBox()

        return
    endIf

    int currentStackData = GetCurrentStackData()
    while ( \
        JArray.getInt( currentStackData, 0 ) == -1 \
        || JArray.getStr( currentStackData, 1 ) == "" \
        || JArray.getInt( currentStackData, 2 ) == -1 \
        || JArray.getInt( currentStackData, 3 ) == -1 \
        || JArray.getInt( currentStackData, 4 ) == -1 \
    )
        Utility.Wait( 0.01 )

        currentStackData = GetCurrentStackData()
    endWhile

    Debug.Notification( "? [" + JArray.getInt( currentStackData, 0 ) + "] " + JArray.getStr( currentStackData, 1 ) )
    Debug.Notification( "TDA: " + JArray.getInt( currentStackData, 2 ) + " - " + JArray.getInt( currentStackData, 3 ) + " - " + JArray.getInt( currentStackData, 4 ) )
endFunction