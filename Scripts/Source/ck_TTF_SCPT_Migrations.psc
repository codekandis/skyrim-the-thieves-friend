scriptName ck_TTF_SCPT_Migrations extends Quest  

string[] function GetVersionMappings()
    string[] versionMappings = new string[ 5 ]
    versionMappings[ 0 ] = "0.1.0"
    versionMappings[ 1 ] = "0.2.0"
    versionMappings[ 2 ] = "0.3.0"
    versionMappings[ 3 ] = "0.3.1"
    versionMappings[ 4 ] = "0.3.2"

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