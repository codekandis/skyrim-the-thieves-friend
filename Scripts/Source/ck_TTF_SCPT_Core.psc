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

event OnInit()
    Initialize()
endEvent

function Initialize()
    _isSetOwnershipRunning  = false
    _isSetOwnershipStopping = false

    _currentStackIndex  = -1
    _currentStackName   = ""
    _currentStackAmount = -1
endFunction

function Log( string asMessage )
    Debug.Trace( "[" + ModLogMessagePrefix + "] " + asMessage )
    Debug.Notification( "[" + ModLogMessagePrefix + "] " + asMessage )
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
        return "Stopped. Processed"
    endIf

    return "Processed"
endFunction

string function GetResultMessageBoxPostfix( int aiProcessedAmount )
    if ( aiProcessedAmount == 1 )
        return "stack"
    endIf

    return "stacks"
endFunction

function WaitUnderCertainConditions()
    while ( IsInMenuMode() == true && _isSetOwnershipStopping == false )
        Utility.Wait( 0.01 )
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

    Actor player = Game.GetPlayer()

    Form[] playerStacks = PO3_SKSEFunctions.AddAllItemsToArray( player, false, abExcludeFavorites, true )

    if ( playerStacks.Length == 0 )
        ShowResultMessageBox( 0 )

        _isSetOwnershipRunning  = false
        _isSetOwnershipStopping = false

        return
    endIf

    int processedAmount  = 0
    ActorBase playerBase = player.GetActorBase()

    int notificationDivisor      = 50
    int firstProcessedStackIndex = playerStacks.Length - 1
    _currentStackIndex           = firstProcessedStackIndex
    while ( _currentStackIndex > -1 && _isSetOwnershipStopping == false )
        bool isFirstProcessedStack       = _currentStackIndex == firstProcessedStackIndex
        bool isDivisibleWithoutRemainder = ( _currentStackIndex + 1 ) - ( _currentStackIndex + 1 ) / notificationDivisor * notificationDivisor == 0

        if ( isFirstProcessedStack == true || isDivisibleWithoutRemainder == true )
            ShowRemainingStacksInfo( _currentStackIndex + 1 )

            Utility.Wait( 0.01 )
        endIf

        processedAmount    += ProcessPlayerStack( abExcludeFavorites, player, playerBase, playerStacks[ _currentStackIndex ] )
        _currentStackIndex -= 1
    endWhile

    _currentStackIndex = -1

    ShowResultMessageBox( processedAmount )

    _isSetOwnershipStopping = false
    _isSetOwnershipRunning  = false
endFunction

int function ProcessPlayerStack( bool abExcludeFavorites, Actor akPlayer, ActorBase akPlayerBase, Form akPlayerStack )
    if ( akPlayerStack == none )
        return 0
    endIf

    WaitUnderCertainConditions()

    if ( _isSetOwnershipStopping == true )
        return 0
    endIf

    _currentStackName = akPlayerStack.GetName()
    bool isFavorite   = Game.IsObjectFavorited( akPlayerStack )

    if ( abExcludeFavorites == true && isFavorite == true )
        ShowSkippingInfo()

        return 0
    endIf

    bool isExcluded = IsExcludedStack( akPlayerStack )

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

    SteelfeathersPapyrusExtensions.SetFormActorOwner( akPlayer, akPlayerStack, akPlayerBase )

    _currentStackAmount = -1
    _currentStackName   = ""

    return 1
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

function ShowResultMessageBox( int aiProcessedAmount )
    string resultMessageBoxPrefix  = GetResultMessageBoxPrefix()
    string resultMessageBoxPostfix = GetResultMessageBoxPostfix( aiProcessedAmount )
    Debug.MessageBox( resultMessageBoxPrefix + " " + aiProcessedAmount + " " + resultMessageBoxPostfix + "." )
endFunction

int function GetCurrentStackData()
    int currentStackData = JArray.object()
    JArray.addInt( currentStackData, _currentStackIndex )
    JArray.addStr( currentStackData, _currentStackName )
    JArray.addInt( currentStackData, _currentStackAmount )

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
        "Stack amount: " \
        + JArray.getInt( currentStackData, 2 ) \
    )
endFunction