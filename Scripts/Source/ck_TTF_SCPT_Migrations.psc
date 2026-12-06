scriptName ck_TTF_SCPT_Migrations extends Quest  

int function GetVersionMappings()
    int versionMappings = JArray.object()
    JArray.addStr( versionMappings, "0.1.0" )
    JArray.addStr( versionMappings, "0.2.0" )
    JArray.addStr( versionMappings, "0.3.0" )
    JArray.addStr( versionMappings, "0.3.1" )
    JArray.addStr( versionMappings, "0.3.2" )
    JArray.addStr( versionMappings, "0.3.3" )
    JArray.addStr( versionMappings, "0.4.0" )
    JArray.addStr( versionMappings, "0.5.0" )
    JArray.addStr( versionMappings, "0.6.0" )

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