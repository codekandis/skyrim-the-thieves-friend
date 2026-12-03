scriptName ck_TTF_SCPT_Core extends Quest

string Property ModName
    string function Get()
        return "The Thieve's Friend"
    endFunction
endProperty

string Property ModLogMessagePrefix
    string function Get()
        return "ckTTF"
    endFunction
endProperty

ObjectReference Property ContainerSetOwnership Auto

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

int _excludedStacks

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

function Log( string asMessage )
    Debug.Trace( "[" + ModLogMessagePrefix + "] " + asMessage )
    Debug.Notification( "[" + ModLogMessagePrefix + "] " + asMessage )
endFunction

int function GetExcludedStackNames()
    int excludedStackNames = JArray.object()
    JValue.retain( excludedStackNames )

    JArray.addStr( excludedStackNames, "Septim" )
    JArray.addStr( excludedStackNames, "Meridia's Beacon" )
    JArray.addStr( excludedStackNames, "Blue Luminous Wheat" )
    JArray.addStr( excludedStackNames, "Glowing Red Wheat" )
    JArray.addStr( excludedStackNames, "Off-Color Wheat" )
    JArray.addStr( excludedStackNames, "Orange-Encrusted Wheat" )
    JArray.addStr( excludedStackNames, "Sickly Green Wheat" )
    JArray.addStr( excludedStackNames, "White Molded Wheat" )

    return excludedStackNames
endFunction

bool function IsInExcludedStackNames( int aiExcludedStackNames, string asStackName )
    int n                       = 0
    int excludedStackNamesCount = JArray.count( aiExcludedStackNames )
    while ( n < excludedStackNamesCount )
        string excludedStackName = JArray.getStr( aiExcludedStackNames, n )

        if ( excludedStackName == asStackName )
            return true
        endIf

        n += 1
    endWhile

    return false
endFunction

int function GetExcludedStacks()
    if ( JValue.isArray( _excludedStacks ) == false )
        _excludedStacks = JValue.retain( \
            JArray.object() \
        )
    endIf

    return _excludedStacks
endFunction

bool function IsExcludedStack( Form akStack )
    if ( akStack == none )
        return false
    endIf

    return JArray.findForm( \
        GetExcludedStacks(), \
        akStack \
    ) > -1
endFunction

bool function ToggleExcludedStack( Form akStack )
    if ( akStack == none )
        return false
    endIf

    int excludedStacks = GetExcludedStacks()
    int stackIndex     = JArray.findForm( excludedStacks, akStack )

    if ( stackIndex > -1 )
        JArray.eraseIndex( excludedStacks, stackIndex )

        return false
    endIf

    JArray.addForm( excludedStacks, akStack )

    return true
endFunction

bool function IsInMenuMode()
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
    while ( IsInMenuMode() == true && _isSetOwnershipStopping == false )
        Utility.Wait( 0.01 )
    endWhile
endFunction

bool function ValidateContainerSetOwnership()
    if ( ContainerSetOwnership == none )
        Debug.MessageBox( "Ownership container is not configured." )
        _isSetOwnershipRunning = false

        return false
    endIf

    if ( ContainerSetOwnership.GetNumItems() != 0 )
        Debug.MessageBox( "Ownership container is not empty. Recover its contents before starting." )
        _isSetOwnershipRunning = false

        return false
    endIf

    return true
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

    if ( ValidateContainerSetOwnership() == false )
        return
    endIf

    string scriptStartNotificationPostfix = GetScriptStartNotificationPostfix( abExcludeFavorites )
    ShowRunningInfo( scriptStartNotificationPostfix )

    Actor player = Game.GetPlayer()

    Form[] playerStacks = PO3_SKSEFunctions.AddAllItemsToArray( player, false, abExcludeFavorites, true )

    if ( playerStacks.Length == 0 )
        ShowResultMessageBox( 0 )

        _isSetOwnershipRunning  = false
        _isSetOwnershipStopping = false

        return
    endIf

    int ownedAmount        = 0
    int excludedStackNames = GetExcludedStackNames()
    ActorBase playerBase   = player.GetActorBase()

    int notificationDivisor      = 10
    int firstProcessedStackIndex = playerStacks.Length - 1
    _currentStackIndex           = firstProcessedStackIndex
    while ( _currentStackIndex > -1 && _isSetOwnershipStopping == false )
        bool isFirstProcessedStack       = _currentStackIndex == firstProcessedStackIndex
        bool isDivisibleWithoutRemainder = ( _currentStackIndex + 1 ) - ( _currentStackIndex + 1 ) / notificationDivisor * notificationDivisor == 0

        if ( isFirstProcessedStack == true || isDivisibleWithoutRemainder == true )
            ShowRemainingStacksInfo( _currentStackIndex + 1 )

            Utility.Wait( 0.01 )
        endIf

        ownedAmount        += ProcessContainerStack( abExcludeFavorites, player, playerBase, playerStacks[ _currentStackIndex ], excludedStackNames )
        _currentStackIndex -= 1
    endWhile

    JValue.release( excludedStackNames )

    _currentStackIndex = -1

    ShowResultMessageBox( ownedAmount )

    _isSetOwnershipStopping = false
    _isSetOwnershipRunning  = false
endFunction

int function ProcessContainerStack( bool abExcludeFavorites, Actor akPlayer, ActorBase akPlayerBase, Form akPlayerStack, int aiExcludedStackNames )
    if ( akPlayerStack == none )
        return 0
    endIf

    _currentStackName = akPlayerStack.GetName()

    WaitUnderCertainConditions()

    if ( _isSetOwnershipStopping == true )
        return 0
    endIf

    bool isFavorite = Game.IsObjectFavorited( akPlayerStack )

    if ( abExcludeFavorites == true && isFavorite == true )
        ShowSkippingInfo()

        return 0
    endIf

    bool isExcluded = IsInExcludedStackNames( aiExcludedStackNames, _currentStackName )

    if ( isExcluded == true )
        ShowSkippingInfo()

        return 0
    endIf

    Form[] questStacks = PO3_SKSEFunctions.GetQuestItems( akPlayer, false, false )

    if ( questStacks.Length > 0 && questStacks.Find( akPlayerStack ) > -1 )
        ShowSkippingInfo()

        return 0
    endIf

    _currentStackAmount = akPlayer.GetItemCount( akPlayerStack )

    if ( _currentStackAmount == 0 )
        return 0
    endIf

    _currentStackDroppedAmount = 0
    _currentStackAddedAmount   = 0

    akPlayer.RemoveItem( akPlayerStack, _currentStackAmount, true, ContainerSetOwnership )

    int remainingAmount = ContainerSetOwnership.GetItemCount( akPlayerStack )

    if ( remainingAmount != _currentStackAmount || akPlayer.GetItemCount( akPlayerStack ) != 0 )
        Log( "Incomplete stack transfer: " + _currentStackName )
        _isSetOwnershipStopping = true
    endIf

    int stolenAmount = 0

    while ( remainingAmount > 0 && _isSetOwnershipStopping == false )
        WaitUnderCertainConditions()

        if ( _isSetOwnershipStopping == false )
            ObjectReference droppedReference = ContainerSetOwnership.DropObject( akPlayerStack, 1 )

            if ( droppedReference == none )
                Log( "Failed to drop: " + _currentStackName )
                _isSetOwnershipStopping = true
            else
                _currentStackDroppedAmount += 1

                int playerAmountBefore = akPlayer.GetItemCount( akPlayerStack )
                bool isStolen          = droppedReference.IsOffLimits()

                if ( isStolen == true )
                    droppedReference.SetActorOwner( akPlayerBase )
                endIf

                akPlayer.AddItem( droppedReference, 1, true )

                if ( akPlayer.GetItemCount( akPlayerStack ) == playerAmountBefore + 1 )
                    _currentStackAddedAmount += 1

                    if ( isStolen == true )
                        stolenAmount += 1
                    endIf
                else
                    Log( "Failed to return dropped reference: " + droppedReference )
                    _isSetOwnershipStopping = true
                    Debug.MessageBox( "Failed to return " + _currentStackName + ". Check the internal cell for reference " + droppedReference + "." )
                endIf
            endIf

            int previousRemainingAmount = remainingAmount
            remainingAmount             = ContainerSetOwnership.GetItemCount( akPlayerStack )

            if ( remainingAmount != previousRemainingAmount - 1 )
                Log( "Unexpected container count: " + _currentStackName )
                _isSetOwnershipStopping = true
            endIf
        endIf
    endWhile

    if ( remainingAmount > 0 )
        ContainerSetOwnership.RemoveItem( akPlayerStack, remainingAmount, true, akPlayer )
    endIf

    if ( ContainerSetOwnership.GetNumItems() != 0 || akPlayer.GetItemCount( akPlayerStack ) != _currentStackAmount )
        Log( "Incomplete inventory recovery: " + _currentStackName )
        _isSetOwnershipStopping = true
        Debug.MessageBox( "Incomplete inventory recovery: " + _currentStackName + ". Check the internal container and cell." )
    endIf

    if ( isFavorite == true && akPlayer.GetItemCount( akPlayerStack ) > 0 )
        PO3_SKSEFunctions.MarkItemAsFavorite( akPlayerStack )
    endIf

    _currentStackAmount        = -1
    _currentStackName          = ""
    _currentStackDroppedAmount = -1
    _currentStackAddedAmount   = -1

    return stolenAmount
endFunction

function ShowStoppingInfo()
    Debug.Notification( "Stopping setting ownership." )
endFunction

function ShowRunningInfo( string asScriptStartNotificationPostfix )
    Debug.Notification( "Running setting ownership (" + asScriptStartNotificationPostfix + " favorites)." )
endFunction

function ShowRemainingStacksInfo( int aiRemainingStacksAmount )
    Debug.Notification( "Remaining stacks: " + aiRemainingStacksAmount )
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

function ShowResultMessageBox( int aiOwnedAmount )
    string resultMessageBoxPrefix  = GetResultMessageBoxPrefix()
    string resultMessageBoxPostfix = GetResultMessageBoxPostfix( aiOwnedAmount )
    Debug.MessageBox( resultMessageBoxPrefix + " " + aiOwnedAmount + " " + resultMessageBoxPostfix + "." )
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
        _isSetOwnershipRunning == true \
        && ( \
            JArray.getInt( currentStackData, 0 ) == -1 \
            || JArray.getStr( currentStackData, 1 ) == "" \
            || JArray.getInt( currentStackData, 2 ) == -1 \
            || JArray.getInt( currentStackData, 3 ) == -1 \
            || JArray.getInt( currentStackData, 4 ) == -1 \
        ) \
    )
        Utility.Wait( 0.01 )

        currentStackData = GetCurrentStackData()
    endWhile

    if ( _isSetOwnershipRunning == false )
        ShowScriptIsNotRunningMessageBox()

        return
    endIf

    Debug.Notification( \
        "? [" \
        + JArray.getInt( currentStackData, 0 ) \
        + "] " \
        + JArray.getStr( currentStackData, 1 ) \
    )
    Debug.Notification( \
        "TDA: " \
        + JArray.getInt( currentStackData, 2 ) \
        + " - " \
        + JArray.getInt( currentStackData, 3 ) \
        + " - " \
        + JArray.getInt( currentStackData, 4 ) \
    )
endFunction