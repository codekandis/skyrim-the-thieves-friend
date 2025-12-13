scriptName ck_TTF_SCPT_Migrations extends Quest  

string[] function GetVersionMappings()
    string[] versionMappings = none

    return versionMappings
endFunction

int function GetVersion()
    return GetVersionMappings().Length
endFunction

string function getSemVerVersion()
    string[] versionMappings = GetVersionMappings()

    if ( versionMappings.Length == 0 )
        return "0.0.0"
    endIf

    return versionMappings[ versionMappings.Length - 1 ]
endFunction