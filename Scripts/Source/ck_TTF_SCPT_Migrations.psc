scriptName ck_TTF_SCPT_Migrations extends Quest  

int function GetVersionMappings()
    int versionMappings = JArray.object()

    return versionMappings
endFunction

int function GetLatestVersion()
    int versionMappings = GetVersionMappings()

    return JArray.count( versionMappings )
endFunction

string function GetLatestSemVerVersion()
    int versionMappings = GetVersionMappings()
    int versionCount    = JArray.count( versionMappings )

    if ( versionCount == 0 )
        return "0.0.0"
    endIf

    return JArray.getStr( versionMappings, versionCount - 1 )
endFunction