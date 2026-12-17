#Region '.\Private\ApiCalls\ConvertTo-ITGlueQueryString.ps1' -1

function ConvertTo-ITGlueQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a query string

    .DESCRIPTION
        The ConvertTo-ITGlueQueryString cmdlet converts & formats a hashtable
        of parameters into a url encoded query string that is later appended to
        the resource uri of an API call

        This is an internal helper function that is used by Invoke-ITGlueRequest

        Conversion rules:
            - $null values are skipped
            - Arrays are sent as comma separated lists
            - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ss.fffZ
            - Booleans are sent as lowercase true\false
            - Hashtables & objects are sent as compressed JSON
            - The square brackets of JSON:API keys such as filter[name] & page[size] are not encoded

    .PARAMETER UriFilter
        Hashtable of query string parameters

    .EXAMPLE
        ConvertTo-ITGlueQueryString -UriFilter @{ 'filter[id]' = 1,2,3; 'page[size]' = 10 }

        Returns 'filter[id]=1,2,3&page[size]=10'

    .EXAMPLE
        ConvertTo-ITGlueQueryString -UriFilter @{ 'filter[archived]' = $false }

        Returns 'filter[archived]=false'

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/ConvertTo-ITGlueQueryString.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [hashtable]$UriFilter
    )

    begin {

        function ConvertTo-QueryValue {
            param ($Value)

            if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }

            if ($Value -is [switch]) { return $Value.IsPresent.ToString().ToLowerInvariant() }

            if ($Value -is [datetime]) {
                return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture)
            }

            if ($Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]) {
                return (ConvertTo-Json -InputObject $Value -Compress -Depth 10)
            }

            return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
        }

    }

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Keys = [string[]]@($UriFilter.Keys)
        [System.Array]::Sort($Keys, [System.StringComparer]::Ordinal)

        $Pairs = foreach ($Key in $Keys) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            # JSON:API keys such as filter[organization_id] keep their square brackets
            $EncodedKey = [System.Uri]::EscapeDataString($Key) -replace '%5B', '[' -replace '%5D', ']'

            if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary]) {

                $Items = @($Value | Where-Object { $null -ne $_ } | ForEach-Object { [System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $_) ) })
                if ($Items.Count -eq 0) { continue }

                "$EncodedKey=$($Items -join ',')"

            }
            else {
                "$EncodedKey=$([System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $Value) ))"
            }

        }

        return ($Pairs -join '&')

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\ConvertTo-ITGlueQueryString.ps1' 105
#Region '.\Private\ApiCalls\Get-ITGlueUriParameter.ps1' -1

function Get-ITGlueUriParameter {
<#
    .SYNOPSIS
        Gets the query string parameters from a public function

    .DESCRIPTION
        The Get-ITGlueUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as query string parameters

        PowerShell common parameters, module parameters (AllResults, Raw, & OutFile), and any
        parameter used elsewhere in the request (path, header, & body parameters) are removed

        This is an internal helper function that is used by all public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters hashtable of the calling function

    .PARAMETER Exclude
        Names of parameters that are not query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to the API parameter name

        Parameters without a mapping are sent using their PascalCase name with the first letter lowercased (Sort = sort)

    .EXAMPLE
        Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ FilterName = 'filter[name]' }

        Returns a hashtable of all bound parameters except common parameters & OrganizationId, FilterName is sent as filter[name]

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Get-ITGlueUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [hashtable]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm',
            'AllResults', 'Raw', 'OutFile'
        ) + $Exclude

    }

    process {

        $UriFilter = @{}

        foreach ($Key in $BoundParameter.Keys) {

            if ($ExcludedParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] } else { $Key.Substring(0,1).ToLowerInvariant() + $Key.Substring(1) }
            $UriFilter[$ApiName] = $BoundParameter[$Key]

        }

        return $UriFilter

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Get-ITGlueUriParameter.ps1' 81
#Region '.\Private\ApiCalls\Invoke-ITGlueRequest.ps1' -1

function Invoke-ITGlueRequest {
<#
    .SYNOPSIS
        Makes an API request to the ITGlue API

    .DESCRIPTION
        The Invoke-ITGlueRequest cmdlet invokes an API request to the ITGlue API

        This is an internal function that is used by all public functions

        GET requests are read-only. Any request that is not a GET request is a write request.
        Write requests are never retried

        The ITGlue API uses the JSON:API format. By default only the data property of a response is
        returned, such as the organizations of /organizations. Use -Raw to return the full response
        (data, meta, links, & included)

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call

        The path is appended to the base URI defined by Add-ITGlueBaseURI

    .PARAMETER UriFilter
        Hashtable of query string parameters to append to the resource uri, such as
        filter[name], page[size], sort, or include

        Arrays are sent as comma separated lists, dates are converted to UTC,
        and booleans are sent as lowercase true\false values

    .PARAMETER Headers
        Hashtable of additional request headers

        The x-api-key header cannot be overwritten

    .PARAMETER Data
        Object to send as the JSON:API request body

        The object is sent as the data property of the request body, such as
        @{ type = 'organizations'; attributes = @{ name = 'Celerium' } }

        An object that already has a single top level data property is sent as is &
        a string is sent as is and must already be JSON

    .PARAMETER AllResults
        Returns all items from an endpoint by requesting every page (page[number]) of the results

        Ignored for write requests

    .PARAMETER Raw
        Returns the full API response object (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Invoke-ITGlueRequest -Method GET -ResourceURI '/organizations' -UriFilter @{ 'page[size]' = 10 }

        Invoke a rest method against the defined resource using the provided query parameters

    .EXAMPLE
        Invoke-ITGlueRequest -ResourceURI '/organizations' -UriFilter @{ 'page[size]' = 1000 } -AllResults

        Returns every organization by requesting every page of the results

    .EXAMPLE
        Invoke-ITGlueRequest -Method PATCH -ResourceURI '/organizations/12345' -Data @{ type = 'organizations'; attributes = @{ name = 'Celerium' } }

        Sends a write request with a JSON:API body

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Invoke-ITGlueRequest.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter()]
        [hashtable]$UriFilter,

        [Parameter()]
        [hashtable]$Headers,

        [Parameter()]
        $Data,

        [Parameter()]
        [switch]$AllResults,

        [Parameter()]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $IsWrite        = $Method -ne 'GET'
        $PageResults    = $AllResults -and -not $IsWrite

        $BaseUri = Get-ITGlueBaseURI -WarningAction SilentlyContinue
        $ApiKey  = Get-ITGlueAPIKey -AsPlainText -WarningAction SilentlyContinue
        if (-not $BaseUri -or -not $ApiKey) {
            throw "No API key or base uri found, please run Add-ITGlueAPIKey & Add-ITGlueBaseURI to continue"
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        $RequestHeaders = @{}
        foreach ($Key in $Headers.Keys) { $RequestHeaders[$Key] = $Headers[$Key] }
        $RequestHeaders['x-api-key'] = $ApiKey
        $ApiKey = $null

        $ResourceURI    = '/' + $ResourceURI.TrimStart('/')
        $JsonDepth      = if ($ITGlueModuleJSONConversionDepth) { [int]$ITGlueModuleJSONConversionDepth } else { 100 }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $AllResponseData    = [System.Collections.Generic.List[object]]::new()
        $AllIncluded        = [System.Collections.Generic.List[object]]::new()
        $LastResponse       = $null
        $MorePages          = $false

        $Filter = @{}
        foreach ($Key in $UriFilter.Keys) { $Filter[$Key] = $UriFilter[$Key] }

        $Page = if ($Filter['page[number]']) { [int]$Filter['page[number]'] } else { 1 }

        $Body = $null
        if ($PSBoundParameters.ContainsKey('Data')) {

            if ($Data -is [string]) { $Body = $Data }
            else {

                # The ITGlue API expects the JSON:API format { "data": { ... } }
                $HasDataProperty = ($Data -is [System.Collections.IDictionary] -and $Data.Count -eq 1 -and $Data.Contains('data')) -or
                                   ($Data -is [System.Management.Automation.PSCustomObject] -and @($Data.PSObject.Properties).Count -eq 1 -and $Data.PSObject.Properties['data'])

                $RequestBody = if ($HasDataProperty) { $Data } else { @{ data = $Data } }
                $Body = ConvertTo-Json -InputObject $RequestBody -Depth $JsonDepth -Compress

            }

        }

        do {

            if ($PageResults) { $Filter['page[number]'] = $Page }

            $QueryString    = ConvertTo-ITGlueQueryString -UriFilter $Filter
            $TargetUri      = $BaseUri + $ResourceURI
            if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

            $InvokeParams = @{
                Method          = $Method
                Uri             = $TargetUri
                Headers         = $RequestHeaders
                UserAgent       = $ITGlueModuleUserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            if ($null -ne $Body) {
                # The body is sent as UTF-8 bytes so that Windows PowerShell does not change the encoding
                $InvokeParams.Body          = [System.Text.Encoding]::UTF8.GetBytes($Body)
                $InvokeParams.ContentType   = 'application/vnd.api+json; charset=utf-8'
            }

            # Keeps the API key out of the debug variable
            $DebugParams = @{} + $InvokeParams
            $DebugParams.Headers = @{} + $RequestHeaders
            $DebugParams.Headers['x-api-key'] = '*******'
            if ($null -ne $Body) { $DebugParams.Body = $Body }
            Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            $RetryCount = 0
            $RetryMax   = 3
            $Response   = $null

            while ($null -eq $Response) {

                try {
                    $WebResponse    = Invoke-WebRequest @InvokeParams
                    $Bytes          = $WebResponse.RawContentStream.ToArray()
                    $ContentType    = "$($WebResponse.Headers['Content-Type'])"

                    # Windows PowerShell decodes responses without a charset as ISO-8859-1
                    $Content = [System.Text.Encoding]::UTF8.GetString($Bytes)

                    if ($ContentType -match 'json' -or $Content.TrimStart() -match '^[\{\[]') {
                        if ($Content.Trim()) { $Response = $Content | ConvertFrom-Json }

                        # An array with zero or one item is not returned as an array when it is converted from JSON
                        if ($Content.TrimStart().StartsWith('[')) { $Response = @($Response | Where-Object { $null -ne $_ }) }
                    }
                    else { $Response = $Content }

                    if ($null -eq $Response -or ($Response -is [string] -and -not $Response.Trim())) { $Response = [PSCustomObject]@{} }
                }
                catch {

                    $ErrorRecord    = $_
                    $StatusCode     = $null
                    $RetryAfter     = $null

                    if ($ErrorRecord.Exception.Response) {
                        $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                        try {
                            $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                            if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                                if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                            }
                            elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                        }
                        catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                    }

                    # Prefer the JSON:API error detail returned by the API
                    $Detail = $ErrorRecord.Exception.Message
                    if ($ErrorRecord.ErrorDetails.Message) {
                        try {
                            $ApiError = $ErrorRecord.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop
                            if ($ApiError.errors) {
                                $Detail = (@($ApiError.errors) | ForEach-Object {
                                    $Parts = @($_.title, $_.detail, $_.source.pointer) | Where-Object { $_ }
                                    $Parts -join ' - '
                                }) -join '; '
                            }
                            elseif ($ApiError.message)  { $Detail = "$($ApiError.message)" }
                            elseif ($ApiError.error)    { $Detail = "$($ApiError.error)" }
                            else                        { $Detail = $ErrorRecord.ErrorDetails.Message }
                        }
                        catch { $Detail = $ErrorRecord.ErrorDetails.Message }
                    }

                    # A write request is never sent again because it could be applied twice
                    $Retryable = (-not $IsWrite) -and ( ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 ) )

                    if (-not $Retryable) {
                        Write-Warning 'The [ Invoke_ITGlueRequest_Parameters & CmdletName_Parameters ] variables can provide extra details'
                        switch ($StatusCode) {
                            401     { throw "Invoke-ITGlueRequest : [ 401 ] Unauthorized, verify the API key - [ $ResourceURI ]" }
                            403     { throw "Invoke-ITGlueRequest : [ 403 ] Forbidden, the API key is not allowed to access this resource - [ $ResourceURI ]" }
                            404     { throw "Invoke-ITGlueRequest : [ 404 ] URI not found - [ $ResourceURI ]" }
                            default { throw "Invoke-ITGlueRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                        }
                    }

                    $RetryCount++
                    if ($RetryCount -ge $RetryMax) {
                        throw "Invoke-ITGlueRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                    }

                    $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                    if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                    Write-Warning "Invoke-ITGlueRequest : [ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                    Start-Sleep -Seconds $WaitTime

                }

            }

            $LastResponse   = $Response
            $MorePages      = $false

            $IsJsonApi = $Response -is [System.Management.Automation.PSCustomObject] -and $Response.PSObject.Properties['data']

            if ($PageResults -and $IsJsonApi) {

                foreach ($Item in @($Response.data)) { if ($null -ne $Item) { $AllResponseData.Add($Item) } }
                if ($Response.PSObject.Properties['included']) {
                    foreach ($Item in @($Response.included)) { if ($null -ne $Item) { $AllIncluded.Add($Item) } }
                }

                $TotalPages = if ($Response.meta -and $Response.meta.'total-pages') { [int]$Response.meta.'total-pages' } else { 1 }
                Write-Verbose "[ $FunctionName ] - Processing page [ $Page ] of [ $TotalPages ]"

                # The last page has a next-page value of null
                $NextPage = if ($Response.meta) { $Response.meta.PSObject.Properties['next-page'] } else { $null }
                $LastPage = $NextPage -and ($null -eq $NextPage.Value)

                if ($Page -lt $TotalPages -and -not $LastPage) {
                    $Page++
                    $MorePages = $true
                }

            }

        } while ($MorePages)

        $IsJsonApi  = $LastResponse -is [System.Management.Automation.PSCustomObject] -and $LastResponse.PSObject.Properties['data']
        $WasPaged   = $PageResults -and $IsJsonApi

        if ($WasPaged -and $Raw) {

            $Meta = [ordered]@{}
            if ($LastResponse.meta) { foreach ($Property in $LastResponse.meta.PSObject.Properties) { $Meta[$Property.Name] = $Property.Value } }
            $Meta['current-page']   = 1
            $Meta['next-page']      = $null
            $Meta['prev-page']      = $null
            $Meta['total-pages']    = 1
            $Meta['total-count']    = $AllResponseData.Count

            $Result = [ordered]@{
                data    = $AllResponseData.ToArray()
                meta    = [PSCustomObject]$Meta
            }
            if ($AllIncluded.Count) { $Result['included'] = $AllIncluded.ToArray() }

            return [PSCustomObject]$Result

        }
        if ($WasPaged)  { return $AllResponseData.ToArray() }
        if ($Raw)       { return $LastResponse }

        if ($IsJsonApi) { return $LastResponse.data }

        return $LastResponse

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-ITGlueRequest.ps1' 346
#Region '.\Private\ApiKeys\Add-ITGlueAPIKey.ps1' -1

function Add-ITGlueAPIKey {
<#
    .SYNOPSIS
        Sets the API key used to authenticate all API calls

    .DESCRIPTION
        The Add-ITGlueAPIKey cmdlet sets the API key which is used to
        authenticate all API calls made to the ITGlue API

        The API key is stored in memory as a SecureString

        ITGlue API keys are created in ITGlue
            Account > Settings > API Keys

        The API key is sent in the x-api-key header of every request

        Use an API key without password access unless passwords are required

    .PARAMETER ApiKey
        Defines your API key as plain text

        If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
        you to enter the API key which will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the API key

    .EXAMPLE
        Add-ITGlueAPIKey

        Prompts to enter in the API key which will be stored as a SecureString

    .EXAMPLE
        Add-ITGlueAPIKey -ApiKey 'your-api-key'

        Converts the API key to a SecureString and stores it in a global variable

    .EXAMPLE
        'your-api-key' | Add-ITGlueAPIKey

        The API key is passed in from the pipeline

    .EXAMPLE
        Add-ITGlueAPIKey -ApiKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the API key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Add-ITGlueAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-ITGlueAPIKey')]
    Param (
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKey) {
                    $SecureString = ConvertTo-SecureString $ApiKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecureString }

        }

        Set-Variable -Name 'ITGlueModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Add-ITGlueAPIKey.ps1' 93
#Region '.\Private\ApiKeys\Get-ITGlueAPIKey.ps1' -1

function Get-ITGlueAPIKey {
<#
    .SYNOPSIS
        Gets the ITGlue API key

    .DESCRIPTION
        The Get-ITGlueAPIKey cmdlet gets the ITGlue API key from
        the global variable and returns it

        By default the API key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API key in plain text

    .EXAMPLE
        Get-ITGlueAPIKey

        Gets the API key and returns it as a SecureString

    .EXAMPLE
        Get-ITGlueAPIKey -AsPlainText

        Gets the API key and returns it as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Get-ITGlueAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($ITGlueModuleApiKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ITGlueModuleApiKey)
                    [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                }
                else { $ITGlueModuleApiKey }

            }
            else { Write-Warning "The ITGlue API key is not set. Run Add-ITGlueAPIKey to set the API key" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-ITGlueAPIKey.ps1' 68
#Region '.\Private\ApiKeys\Remove-ITGlueAPIKey.ps1' -1

function Remove-ITGlueAPIKey {
<#
    .SYNOPSIS
        Removes the ITGlue API key from the global variable

    .DESCRIPTION
        The Remove-ITGlueAPIKey cmdlet removes the ITGlue API key
        from the global variable

    .EXAMPLE
        Remove-ITGlueAPIKey

        Removes the ITGlue API key from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Remove-ITGlueAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$ITGlueModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('ITGlueModuleApiKey')) {
                Remove-Variable -Name 'ITGlueModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The ITGlue API key is not set. Nothing to remove" }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Remove-ITGlueAPIKey.ps1' 41
#Region '.\Private\ApiKeys\Test-ITGlueAPIKey.ps1' -1

function Test-ITGlueAPIKey {
<#
    .SYNOPSIS
        Test the ITGlue API key

    .DESCRIPTION
        The Test-ITGlueAPIKey cmdlet tests the base URI & API key that
        are defined by the Add-ITGlueBaseURI & Add-ITGlueAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request to the /regions endpoint that
        only asks for one region

        A 200 status code means the base URI & API key are valid. A 401 status code means
        the API key was not accepted & a 403 status code means the key is valid but is
        not allowed to read the resource

    .PARAMETER BaseUri
        Define the base URI for the ITGlue API connection
        using ITGlue's URI or a custom URI

        By default the value used is the one defined by the
        Add-ITGlueBaseURI function

    .EXAMPLE
        Test-ITGlueAPIKey

        Tests the base URI & API key that are defined by the
        Add-ITGlueBaseURI & Add-ITGlueAPIKey cmdlets

    .EXAMPLE
        Test-ITGlueAPIKey -BaseUri https://myapi.gateway.celerium.org

        Tests the defined base URI & the API key that was defined by
        the Add-ITGlueAPIKey cmdlet

        The full test uri in this example is:
            https://myapi.gateway.celerium.org/regions?page[size]=1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Test-ITGlueAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $ITGlueModuleBaseURI
    )

    begin { $ResourceUri = '/regions?page[size]=1' }

    process {

        $ApiKey = Get-ITGlueAPIKey -AsPlainText -WarningAction SilentlyContinue

        if ([bool]$BaseUri -eq $false -or [bool]$ApiKey -eq $false) {
            Write-Error "The BaseUri and or API key are not set. Please run the Add-ITGlueAPIKey & Add-ITGlueBaseURI cmdlets before running this function"
            return
        }

        $TargetUri = $BaseUri.TrimEnd('/') + $ResourceUri
        Write-Verbose "Testing the API key against [ $TargetUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Headers = @{
                'x-api-key' = $ApiKey
            }

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = $Headers
                'UserAgent'         = $ITGlueModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message
                URI                 = $TargetUri
            }

        }
        finally {
            $Headers    = $null
            $ApiKey     = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $TargetUri
            }

        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Test-ITGlueAPIKey.ps1' 126
#Region '.\Private\BaseUri\Add-ITGlueBaseURI.ps1' -1

function Add-ITGlueBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the ITGlue API connection

    .DESCRIPTION
        The Add-ITGlueBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseURI
        Sets the base URI for the ITGlue API connection

        The URL must use https

        Default value: https://api.itglue.com

    .PARAMETER DataCenter
        Defines the data center to use, which sets a predefined base URI

        Allowed values:
        'US', 'EU', 'AU'

        US = https://api.itglue.com
        EU = https://api.eu.itglue.com
        AU = https://api.au.itglue.com

    .EXAMPLE
        Add-ITGlueBaseURI

        The base URI will use https://api.itglue.com

    .EXAMPLE
        Add-ITGlueBaseURI -DataCenter EU

        The base URI will use https://api.eu.itglue.com

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-ITGlueBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Add-ITGlueBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-ITGlueBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://api.itglue.com',

        [Parameter(Mandatory = $true, ParameterSetName = 'DataCenter')]
        [ValidateSet('US', 'EU', 'AU')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'DataCenter') {
            switch ($DataCenter) {
                'US' { $BaseURI = 'https://api.itglue.com' }
                'EU' { $BaseURI = 'https://api.eu.itglue.com' }
                'AU' { $BaseURI = 'https://api.au.itglue.com' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://api.itglue.com"
        }

        # A gateway or proxy can use a path, the query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'ITGlueModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Add-ITGlueBaseURI.ps1' 91
#Region '.\Private\BaseUri\Get-ITGlueBaseURI.ps1' -1

function Get-ITGlueBaseURI {
<#
    .SYNOPSIS
        Shows the ITGlue base URI

    .DESCRIPTION
        The Get-ITGlueBaseURI cmdlet shows the ITGlue base URI from
        the global variable

    .EXAMPLE
        Get-ITGlueBaseURI

        Shows the ITGlue base URI value defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Get-ITGlueBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {}

    process {

        if ([bool]$ITGlueModuleBaseURI) { $ITGlueModuleBaseURI }
        else { Write-Warning "The ITGlue base URI is not set. Run Add-ITGlueBaseURI to set the base URI." }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-ITGlueBaseURI.ps1' 37
#Region '.\Private\BaseUri\Remove-ITGlueBaseURI.ps1' -1

function Remove-ITGlueBaseURI {
<#
    .SYNOPSIS
        Removes the ITGlue base URI global variable

    .DESCRIPTION
        The Remove-ITGlueBaseURI cmdlet removes the ITGlue base URI from
        the global variable

    .EXAMPLE
        Remove-ITGlueBaseURI

        Removes the ITGlue base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Remove-ITGlueBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$ITGlueModuleBaseURI) {

            $true   {
                if ($PSCmdlet.ShouldProcess('ITGlueModuleBaseURI')) {
                    Remove-Variable -Name 'ITGlueModuleBaseURI' -Scope Global -Force
                }
            }
            $false  { Write-Warning "The ITGlue base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Remove-ITGlueBaseURI.ps1' 45
#Region '.\Private\ModuleSettings\Export-ITGlueModuleSettings.ps1' -1

function Export-ITGlueModuleSettings {
<#
    .SYNOPSIS
        Exports the ITGlue BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-ITGlueModuleSettings cmdlet exports the ITGlue BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the ITGLUE_BASE_URI &
        ITGLUE_API_KEY environment variables or a secret store instead

    .PARAMETER ITGlueConfigPath
        Define the location to store the ITGlue configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigFile
        Define the name of the ITGlue configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-ITGlueModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's ITGlue configuration file located at:
            $env:USERPROFILE\Celerium.ITGlue\config.psd1

    .EXAMPLE
        Export-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -ITGlueConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's ITGlue configuration file located at:
            C:\Celerium.ITGlue\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Export-ITGlueModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('ITGlueConfPath')]
        [string]$ITGlueConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.ITGlue"}else{".Celerium.ITGlue"}) ),

        [Parameter()]
        [Alias('ITGlueConfFile')]
        [string]$ITGlueConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the ITGLUE_BASE_URI & ITGLUE_API_KEY environment variables or a more secure & cross-platform storage method"
        }

        $ITGlueConfig = Join-Path -Path $ITGlueConfigPath -ChildPath $ITGlueConfigFile

        $GlobalModuleVariables = @('ITGlueModuleBaseURI', 'ITGlueModuleApiKey', 'ITGlueModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export ITGlue Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $ITGlueModuleApiKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $ITGlueConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $ITGlueConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    ITGlueModuleBaseURI             = '$($ITGlueModuleBaseURI -replace "'","''")'
    ITGlueModuleApiKey              = '$SecureString'
    ITGlueModuleJSONConversionDepth = '$ITGlueModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $ITGlueConfig -Force

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Export-ITGlueModuleSettings.ps1' 105
#Region '.\Private\ModuleSettings\Get-ITGlueModuleSettings.ps1' -1

function Get-ITGlueModuleSettings {
<#
    .SYNOPSIS
        Gets the saved ITGlue configuration settings

    .DESCRIPTION
        The Get-ITGlueModuleSettings cmdlet gets the saved ITGlue configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigPath
        Define the location to store the ITGlue configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigFile
        Define the name of the ITGlue configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the ITGlue configuration file

    .EXAMPLE
        Get-ITGlueModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-ITGlueModuleSettings

        The default location of the ITGlue configuration file is:
            $env:USERPROFILE\Celerium.ITGlue\config.psd1

    .EXAMPLE
        Get-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -ITGlueConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the ITGlue configuration file in this example is:
            C:\Celerium.ITGlue\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Get-ITGlueModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [Alias('ITGlueConfPath')]
        [string]$ITGlueConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.ITGlue"}else{".Celerium.ITGlue"}) ),

        [Parameter()]
        [Alias('ITGlueConfFile')]
        [string]$ITGlueConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $ITGlueConfig = Join-Path -Path $ITGlueConfigPath -ChildPath $ITGlueConfigFile
    }

    process {

        if (Test-Path -Path $ITGlueConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $ITGlueConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $ITGlueConfigPath -Filename $ITGlueConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $ITGlueConfig ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Get-ITGlueModuleSettings.ps1' 92
#Region '.\Private\ModuleSettings\Import-ITGlueModuleSettings.ps1' -1

function Import-ITGlueModuleSettings {
<#
    .SYNOPSIS
        Imports the ITGlue BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-ITGlueModuleSettings cmdlet imports the ITGlue BaseURI, API, & JSON configuration
        information stored in the ITGlue configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

        The ITGLUE_BASE_URI & ITGLUE_API_KEY environment variables are also supported and take
        precedence over the values stored in the configuration file

        When no base URI is found the default base URI (https://api.itglue.com) is used

    .PARAMETER ITGlueConfigPath
        Define the location to store the ITGlue configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigFile
        Define the name of the ITGlue configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-ITGlueModuleSettings

        Validates that the configuration file created with the Export-ITGlueModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the ITGlue configuration file is:
            $env:USERPROFILE\Celerium.ITGlue\config.psd1

    .EXAMPLE
        Import-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -ITGlueConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-ITGlueModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the ITGlue configuration file in this example is:
            C:\Celerium.ITGlue\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Import-ITGlueModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('ITGlueConfPath')]
        [string]$ITGlueConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.ITGlue"}else{".Celerium.ITGlue"}) ),

        [Parameter()]
        [Alias('ITGlueConfFile')]
        [string]$ITGlueConfigFile = 'config.psd1'
    )

    begin {

        $ITGlueConfig = Join-Path -Path $ITGlueConfigPath -ChildPath $ITGlueConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '2.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.ITGlue/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.ITGlue/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.ITGlue/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "ITGlueModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "ITGlueModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $ITGlueConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $ITGlueConfig -ErrorAction Stop

                if ($TempConfig.ITGlueModuleBaseURI) {
                    Add-ITGlueBaseURI -BaseURI $TempConfig.ITGlueModuleBaseURI
                }

                if ($TempConfig.ITGlueModuleJSONConversionDepth) {
                    Set-Variable -Name "ITGlueModuleJSONConversionDepth" -Value ([int]$TempConfig.ITGlueModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.ITGlueModuleApiKey) {
                    $ApiKey = ConvertTo-SecureString $TempConfig.ITGlueModuleApiKey
                    Set-Variable -Name "ITGlueModuleApiKey" -Value $ApiKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.ITGlue Module configuration loaded successfully from [ $ITGlueConfig ]"
            }
            catch {
                Write-Warning "The Celerium.ITGlue Module configuration at [ $ITGlueConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ITGlueConfig ] run Add-ITGlueAPIKey to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:ITGLUE_BASE_URI) {
            try { Add-ITGlueBaseURI -BaseURI $env:ITGLUE_BASE_URI }
            catch { Write-Warning "The ITGLUE_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:ITGLUE_API_KEY) {
            Add-ITGlueAPIKey -ApiKey $env:ITGLUE_API_KEY
        }

        # The default (US) base URI is used when no base URI was defined
        if (-not $ITGlueModuleBaseURI) { Add-ITGlueBaseURI }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Import-ITGlueModuleSettings.ps1' 135
#Region '.\Private\ModuleSettings\Initialize-ITGlueModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-ITGlueModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-ITGlueModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-ITGlueModuleSettings.ps1' -1

function Remove-ITGlueModuleSettings {
<#
    .SYNOPSIS
        Removes the stored ITGlue configuration folder

    .DESCRIPTION
        The Remove-ITGlueModuleSettings cmdlet removes the ITGlue folder and its files
        This cmdlet also has the option to remove sensitive ITGlue variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER ITGlueConfigPath
        Define the location of the ITGlue configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.ITGlue

    .PARAMETER AndVariables
        Define if sensitive ITGlue variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-ITGlueModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the ITGlue configuration folder is:
            $env:USERPROFILE\Celerium.ITGlue

    .EXAMPLE
        Remove-ITGlueModuleSettings -ITGlueConfigPath C:\Celerium.ITGlue -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive ITGlue variables exist then they are removed as well

        The location of the ITGlue configuration folder in this example is:
            C:\Celerium.ITGlue

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Internal/Remove-ITGlueModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [Alias('ITGlueConfPath')]
        [string]$ITGlueConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.ITGlue"}else{".Celerium.ITGlue"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $ITGlueConfigPath)  {

            Remove-Item -Path $ITGlueConfigPath -Recurse -Force -WhatIf:$WhatIfPreference

            If ($AndVariables) {
                Remove-ITGlueAPIKey
                Remove-ITGlueBaseURI
            }

            if ($WhatIfPreference -eq $false) {

                if (!(Test-Path $ITGlueConfigPath)) {
                    Write-Output "The Celerium.ITGlue configuration folder has been removed successfully from [ $ITGlueConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.ITGlue configuration folder could not be removed from [ $ITGlueConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $ITGlueConfigPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Remove-ITGlueModuleSettings.ps1' 92
#Region '.\Public\Attachments\Get-ITGlueAttachment.ps1' -1

function Get-ITGlueAttachment {
<#
    .SYNOPSIS
        List all attachments for a specific resource / Retrieve a specific attachment

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueAttachment cmdlet invokes the GET method of the /{resource_type}/{resource_id}/relationships/attachments endpoint (List all attachments for a specific resource)

        Returns a list of attachments for the specified resource. The attachments are returned in the order they were created, with the most recent attachments appearing first by default.

        Parameter set [ ById ] - The Get-ITGlueAttachment cmdlet invokes the GET method of the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint (Retrieve a specific attachment)

        Returns the details of a specific attachment identified by its ID. The attachment must belong to the specified parent resource.

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Id
        Attachment ID

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345

        Returns the result of the /{resource_type}/{resource_id}/relationships/attachments endpoint

    .EXAMPLE
        Get-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Id 12345

        Returns the result of the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint

    .NOTES
        Endpoint : GET /{resource_type}/{resource_id}/relationships/attachments
        Endpoint : GET /{resource_type}/{resource_id}/relationships/attachments/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/Get-ITGlueAttachment.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true, Position = 2, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Id'
            }
            default {
                $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId'
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Attachments\Get-ITGlueAttachment.ps1' 109
#Region '.\Public\Attachments\New-ITGlueAttachment.ps1' -1

function New-ITGlueAttachment {
<#
    .SYNOPSIS
        Create an attachment for a specific object ID

    .DESCRIPTION
        The New-ITGlueAttachment cmdlet invokes the POST method of the /{resource_type}/{resource_id}/relationships/attachments endpoint (Create an attachment for a specific object ID)

        Attaches a file to the asset specified in the ID parameter. Returns the created object if successful. Can also be used to add multiple attachments to an asset in bulk.

        Attachments are uploaded by including media data on the asset the attachment is associated with. Attachments can be encoded and passed in JSON format for direct upload, in which case the file has to be strict encoded. You need to convert it using something like [www.freeformatter.com/base64-encoder.html](https://www.freeformatter.com/base64-encoder.html). This produces a string of text that goes into the 'content' field. Note that the name of the attachment displayed on the asset view screen will be taken from the 'file_name' attribute.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "attachments",
            "attributes": {
              "attachment": {
                "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
                "file_name": "test.png"
              }
            }
          }
        }

        To create multiple attachments, the JSON object will look something like:

        {
          "data": [
            {
              "type": "attachments",
              "attributes": {
                "attachment": {
                  "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
                  "file_name": "test.png"
                }
              }
            },
            {
              "type": "attachments",
              "attributes": {...}
            }
          ]
        }

        Multipart requests can also be used to create attachment with uploaded file. Here is a sample curl request:

        curl -v \
        -H "Content-Type: multipart/form-data" \
        -H "x-api-key: ITG.**************************" \
        -X POST \
        -F "data[type]=attachments" \
        -F "data[attributes][attachment]=@test.png" \
        http://api.itglue.com/api/configurations/1/relationships/attachments'

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the POST request to the /{resource_type}/{resource_id}/relationships/attachments endpoint without sending it

    .NOTES
        Endpoint : POST /{resource_type}/{resource_id}/relationships/attachments

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/New-ITGlueAttachment.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Attachments\New-ITGlueAttachment.ps1' 145
#Region '.\Public\Attachments\Remove-ITGlueAttachment.ps1' -1

function Remove-ITGlueAttachment {
<#
    .SYNOPSIS
        Delete multiple attachments

    .DESCRIPTION
        The Remove-ITGlueAttachment cmdlet invokes the DELETE method of the /{resource_type}/{resource_id}/relationships/attachments endpoint (Delete multiple attachments)

        Deletes one or more specified attachments. Returns the deleted attachments and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "attachments",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "attachments",
              "attributes": {
                "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - attachments
        - attributes (object):
          - id (integer)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /{resource_type}/{resource_id}/relationships/attachments endpoint without sending it

    .NOTES
        Endpoint : DELETE /{resource_type}/{resource_id}/relationships/attachments

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/Remove-ITGlueAttachment.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Attachments\Remove-ITGlueAttachment.ps1' 123
#Region '.\Public\Attachments\Set-ITGlueAttachment.ps1' -1

function Set-ITGlueAttachment {
<#
    .SYNOPSIS
        Update an attachment for a particular resource

    .DESCRIPTION
        The Set-ITGlueAttachment cmdlet invokes the PATCH method of the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint (Update an attachment for a particular resource)

        Updates the details of an existing attachment. Only the attachment name that is displayed on the asset view screen can be changed. The original 'file_name' can't be changed.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "attachments",
            "attributes": {
              "name": "new_name.png"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Id
        Attachment ID

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - attachments
        - attributes (object):
          - id (integer)
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueAttachment -ResourceType 'checklists' -ResourceId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /{resource_type}/{resource_id}/relationships/attachments/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /{resource_type}/{resource_id}/relationships/attachments/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Attachments/Set-ITGlueAttachment.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true, Position = 2, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/attachments/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Attachments\Set-ITGlueAttachment.ps1' 123
#Region '.\Public\Checklists\Get-ITGlueChecklist.ps1' -1

function Get-ITGlueChecklist {
<#
    .SYNOPSIS
        List all checklists in your account / List all checklists for a particular organization / Retrieve a checklist / Retrieve a checklist for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /checklists endpoint (List all checklists in your account)

        Returns a list of checklists in your account.

        Parameter set [ ByOrganization ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/checklists endpoint (List all checklists for a particular organization)

        Returns a list of checklists in your account.

        Parameter set [ ById ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /checklists/{id} endpoint (Retrieve a checklist)

        Returns the details of an existing checklist.

        Parameter set [ ByOrganizationById ] - The Get-ITGlueChecklist cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/checklists/{id} endpoint (Retrieve a checklist for a particular organization)

        Returns the details of an existing checklist.

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'attachments', 'checklist_tasks', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'attachments', 'checklist_tasks', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'completed', 'created_at', 'updated_at'

        Allowed values:
        'completed', '-completed', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueChecklist

        Returns the result of the /checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -AllResults

        Returns every item from the /checklists endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/checklists endpoint

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/checklists endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueChecklist -Id 12345

        Returns the result of the /checklists/{id} endpoint

    .EXAMPLE
        Get-ITGlueChecklist -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/checklists/{id} endpoint

    .NOTES
        Endpoint : GET /checklists
        Endpoint : GET /organizations/{organization_id}/relationships/checklists
        Endpoint : GET /checklists/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/checklists/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Checklists/Get-ITGlueChecklist.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('attachments', 'checklist_tasks', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('completed', '-completed', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Checklists\Get-ITGlueChecklist.ps1' 220
#Region '.\Public\Checklists\Remove-ITGlueChecklist.ps1' -1

function Remove-ITGlueChecklist {
<#
    .SYNOPSIS
        Delete multiple checklists / Delete multiple checklists for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueChecklist cmdlet invokes the DELETE method of the /checklists endpoint (Delete multiple checklists)

        Deletes one or more specified checklists.

        Parameter set [ ByOrganization ] - The Remove-ITGlueChecklist cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/checklists endpoint (Delete multiple checklists for a particular organization)

        Deletes one or more specified checklists.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - checklists
        - attributes (object):
          - id (integer)

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        The IDs of the checklists to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueChecklist -Data @{} -WhatIf

        Shows the DELETE request to the /checklists endpoint without sending it

    .EXAMPLE
        Remove-ITGlueChecklist -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/checklists endpoint without sending it

    .NOTES
        Endpoint : DELETE /checklists
        Endpoint : DELETE /organizations/{organization_id}/relationships/checklists

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Checklists/Remove-ITGlueChecklist.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64[]]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'checklists'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
            default {
                $ResourceUri = "/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'checklists'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Checklists\Remove-ITGlueChecklist.ps1' 133
#Region '.\Public\Checklists\Set-ITGlueChecklist.ps1' -1

function Set-ITGlueChecklist {
<#
    .SYNOPSIS
        Update multiple checklists / Update multiple checklists for a particular organization / Update a checklist / Update a checklist for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /checklists endpoint (Update multiple checklists)

        Updates a list of checklists.

        Parameter set [ ByOrganization ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/checklists endpoint (Update multiple checklists for a particular organization)

        Updates a list of checklists.

        Parameter set [ ById ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /checklists/{id} endpoint (Update a checklist)

        Updates an existing checklist. Returns the updated object if successful.

        JSON data object must be located in request body:

        {
          "data": {
            "type": "checklists",
            "attributes": {
              "name": "Checklist Name",
              "description": "Checklist Description"
            }
          }
        }

        Example return value:

        {
          "data": {
            "id": "20",
            "type": "checklists",
            "attributes": {
              "assignee_id": 1,
              "assignee-name": "assigee's name",
              "creator_id": 1,
              "creator-name": "creator's name"
              "completed": true,
              "description": "Checklist Description",
              "due_date": '2018-01-01',
              "name": "Checklist Name",
              "created-at": "2017-10-19T22:31:00.000Z",
              "updated-at": "2017-10-19T22:31:00.000Z"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueChecklist cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/checklists/{id} endpoint (Update a checklist for a particular organization)

        Updates an existing checklist. Returns the updated object if successful.

        JSON data object must be located in request body:

        {
          "data": {
            "type": "checklists",
            "attributes": {
              "name": "Checklist Name",
              "description": "Checklist Description"
            }
          }
        }

        Example return value:

        {
          "data": {
            "id": "20",
            "type": "checklists",
            "attributes": {
              "assignee_id": 1,
              "assignee-name": "assigee's name",
              "creator_id": 1,
              "creator-name": "creator's name"
              "completed": true,
              "description": "Checklist Description",
              "due_date": '2018-01-01',
              "name": "Checklist Name",
              "created-at": "2017-10-19T22:31:00.000Z",
              "updated-at": "2017-10-19T22:31:00.000Z"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - checklists
        - attributes (object):
          - assignee_id (integer)
          - checklist_template_id (integer) - Required when creating a checklist from a checklist template. \
          - completed (boolean)
          - description (string)
          - due_date (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_id (integer)
          - restricted (boolean)

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueChecklist -Data @{} -WhatIf

        Shows the PATCH request to the /checklists endpoint without sending it

    .EXAMPLE
        Set-ITGlueChecklist -OrganizationId 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/checklists endpoint without sending it

    .EXAMPLE
        Set-ITGlueChecklist -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /checklists/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueChecklist -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/checklists/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /checklists
        Endpoint : PATCH /organizations/{organization_id}/relationships/checklists
        Endpoint : PATCH /checklists/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/checklists/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Checklists/Set-ITGlueChecklist.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ById' {
                $ResourceUri = "/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/checklists/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/checklists"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Checklists\Set-ITGlueChecklist.ps1' 229
#Region '.\Public\ConfigurationInterfaces\Get-ITGlueConfigurationInterface.ps1' -1

function Get-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        List all configuration interfaces for a particular configuration / Retrieve a configuration interface

    .DESCRIPTION
        Parameter set [ ByConfiguration ] - The Get-ITGlueConfigurationInterface cmdlet invokes the GET method of the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint (List all configuration interfaces for a particular configuration)

        Returns the configuration interfaces for a specified configuration.

        Example return value:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": true,
                "name": "Ethernet Card",
                "ip-address": "10.10.1.111",
                "mac-address":"C4:7A:92:14:3D:78",
                "notes": null,
                "id": 63,
                "created-at": "2017-05-14T18:15:28.000Z",
                "updated-at": "2017-05-29T20:55:16.000Z"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": false,
                "name": "WLAN Card",
                "ip-address": "10.0.1.23",
                "mac-address":"D4:6A:91:13:2D:77",
                "notes": "Fujitsu 802.11b Wireless LAN Adapter(A)",
                "id": 64,
                "created-at": "2017-05-14T18:15:28.000Z",
                "updated-at": "2017-05-29T20:55:16.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueConfigurationInterface cmdlet invokes the GET method of the /configuration_interfaces/{id} endpoint (Retrieve a configuration interface)

        Returns the details of an existing configuration interface.

        Example return value:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": null,
              "ip-address": "10.10.2.231",
              "mac-address":"D4:6A:91:13:2D:77",
              "notes": null,
              "id": 68,
              "created-at": "2017-05-14T18:15:28.000Z",
              "updated-at": "2017-05-29T20:55:16.000Z"
            }
          }
        }

        Parameter set [ ByConfigurationById ] - The Get-ITGlueConfigurationInterface cmdlet invokes the GET method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Retrieve a configuration interface)

        Returns the details of an existing configuration interface.

        Example return value:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": null,
              "ip-address": "10.10.2.231",
              "mac-address":"D4:6A:91:13:2D:77",
              "notes": null,
              "id": 68,
              "created-at": "2017-05-14T18:15:28.000Z",
              "updated-at": "2017-05-29T20:55:16.000Z"
            }
          }
        }

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterIpAddress
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

        Allowed values:
        'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345

        Returns the result of the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345 -AllResults

        Returns every item from the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueConfigurationInterface -Id 12345

        Returns the result of the /configuration_interfaces/{id} endpoint

    .EXAMPLE
        Get-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345

        Returns the result of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint

    .NOTES
        Endpoint : GET /configurations/{configuration_id}/relationships/configuration_interfaces
        Endpoint : GET /configuration_interfaces/{id}
        Endpoint : GET /configurations/{configuration_id}/relationships/configuration_interfaces/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Get-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByConfiguration')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfiguration')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfigurationById')]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByConfigurationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [string]$FilterIpAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByConfiguration')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByConfigurationById' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Id'
            }
            default {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterIpAddress' = 'filter[ip_address]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\ConfigurationInterfaces\Get-ITGlueConfigurationInterface.ps1' 243
#Region '.\Public\ConfigurationInterfaces\New-ITGlueConfigurationInterface.ps1' -1

function New-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        Create a configuration interface / Create a configuration interface for a particular configuration

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueConfigurationInterface cmdlet invokes the POST method of the /configuration_interfaces endpoint (Create a configuration interface)

        Creates a new configuration interface under the configuration specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple configuration interfaces to a configuration in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "LAN",
              "ip-address": "10.10.2.209"
            }
          }
        }

        To create multiple configuration interfaces, the JSON object will look something like:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": true,
                "name": "LAN",
                "ip-address": "10.10.2.209"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "ip-address": "10.0.1.23"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "mac-address":"D4:6A:91:13:2D:77"
              }
            }
          ]
        }

        Parameter set [ ByConfiguration ] - The New-ITGlueConfigurationInterface cmdlet invokes the POST method of the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint (Create a configuration interface for a particular configuration)

        Creates a new configuration interface under the configuration specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple configuration interfaces to a configuration in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "LAN",
              "ip-address": "10.10.2.209"
            }
          }
        }

        To create multiple configuration interfaces, the JSON object will look something like:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "primary": true,
                "name": "LAN",
                "ip-address": "10.10.2.209"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "ip-address": "10.0.1.23"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "name": "Public",
                "mac-address":"D4:6A:91:13:2D:77"
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_interfaces
        - attributes (object):
          - configuration_id (integer) - Not required when using nested relationship routes
          - id (integer) - Required identifier for bulk updates
          - ip_address (string) - IP4 and IP6 are supported
          - mac_address (string) - Must be a valid MAC address
          - name (string)
          - notes (string)
          - primary (boolean)

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueConfigurationInterface -Data @{} -WhatIf

        Shows the POST request to the /configuration_interfaces endpoint without sending it

    .EXAMPLE
        New-ITGlueConfigurationInterface -ConfigurationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /configurations/{configuration_id}/relationships/configuration_interfaces endpoint without sending it

    .NOTES
        Endpoint : POST /configuration_interfaces
        Endpoint : POST /configurations/{configuration_id}/relationships/configuration_interfaces

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/New-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfiguration')]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByConfiguration')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByConfiguration' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationInterfaces\New-ITGlueConfigurationInterface.ps1' 204
#Region '.\Public\ConfigurationInterfaces\Remove-ITGlueConfigurationInterface.ps1' -1

function Remove-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        Delete a configuration interface

    .DESCRIPTION
        The Remove-ITGlueConfigurationInterface cmdlet invokes the DELETE method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Delete a configuration interface)

        Delete a configuration interface. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /configurations/{configuration_id}/relationships/configuration_interfaces/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Remove-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationInterfaces\Remove-ITGlueConfigurationInterface.ps1' 83
#Region '.\Public\ConfigurationInterfaces\Set-ITGlueConfigurationInterface.ps1' -1

function Set-ITGlueConfigurationInterface {
<#
    .SYNOPSIS
        Update multiple configuration interfaces / Update a configuration interface

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configuration_interfaces endpoint (Update multiple configuration interfaces)

        Updates a list of configuration interfaces, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "configuration-interfaces",
              "attributes": {
                "id": 115,
                "primary": true,
                "name": "Ethernet",
                "ip-address": "10.10.2.254"
              }
            },
            {
              "type": "configuration-interfaces",
              "attributes": {
                "id": 116,
                "name": "Public",
                "ip-address": "10.0.1.23",
                "mac-address":"D4:6A:91:13:2D:77"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configuration_interfaces/{id} endpoint (Update a configuration interface)

        Updates the details of an existing configuration interface. Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "Ethernet",
              "ip-address": "10.10.2.254",
              "mac-address":"D4:6A:91:13:2D:77"
            }
          }
        }

        Parameter set [ ByConfigurationById ] - The Set-ITGlueConfigurationInterface cmdlet invokes the PATCH method of the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint (Update a configuration interface)

        Updates the details of an existing configuration interface. Returns 422 Bad Request error if trying to update an externally synced, primary IP address.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-interfaces",
            "attributes": {
              "primary": true,
              "name": "Ethernet",
              "ip-address": "10.10.2.254",
              "mac-address":"D4:6A:91:13:2D:77"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_interfaces
        - attributes (object):
          - configuration_id (integer) - Not required when using nested relationship routes
          - id (integer) - Required identifier for bulk updates
          - ip_address (string) - IP4 and IP6 are supported
          - mac_address (string) - Must be a valid MAC address
          - name (string)
          - notes (string)
          - primary (boolean)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterIpAddress
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ConfigurationId
        Only required for nested relationships route.

        Notes: Must be a valid configuration ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueConfigurationInterface -Data @{} -WhatIf

        Shows the PATCH request to the /configuration_interfaces endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfigurationInterface -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configuration_interfaces/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfigurationInterface -ConfigurationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configurations/{configuration_id}/relationships/configuration_interfaces/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /configuration_interfaces
        Endpoint : PATCH /configuration_interfaces/{id}
        Endpoint : PATCH /configurations/{configuration_id}/relationships/configuration_interfaces/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationInterfaces/Set-ITGlueConfigurationInterface.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByConfigurationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByConfigurationById')]
        [Alias('configuration_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ConfigurationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByConfigurationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterIpAddress,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByConfigurationById' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($ConfigurationId))/relationships/configuration_interfaces/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ConfigurationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configuration_interfaces"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterIpAddress' = 'filter[ip_address]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationInterfaces\Set-ITGlueConfigurationInterface.ps1' 215
#Region '.\Public\Configurations\Get-ITGlueConfiguration.ps1' -1

function Get-ITGlueConfiguration {
<#
    .SYNOPSIS
        List all configurations in your account / List all configurations for a particular organization / Retrieve a configuration / Retrieve a configuration for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /configurations endpoint (List all configurations in your account)

        Returns a list of configurations for all organizations or for a specified organization.

        Example return value with the 'configuration_interfaces' parameter included:

        {
          "data": [
            {
              "id": "455",
              "type": "configurations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://mycompany.itglue.com/2/configurations/455",
                "name": "HF-SF-CJ452JK",
                "hostname": "HFSFCJ452JK",
                "primary-ip": "10.10.2.231",
                "mac-address": "18-5E-0F-ED-99-9J",
                "serial-number": "C03R3LT7THV8",
                "asset-tag": "BP6549",
                "position": null,
                "installed-by": null,
                "purchased-by": null,
                "notes": null,
                "operating-system-notes": null,
                "warranty-expires-at": "2018-05-05",
                "mitp-device-expiration-date": "2025-06-30",
                "mitp-end-of-life-date": "2026-12-31",
                "installed-at": "2010-05-20",
                "purchased-at": "2010-05-05",
                "created-at": "2016-09-14T18:15:28.000Z",
                "updated-at": "2016-09-29T20:55:16.000Z",
                "organization-short-name": "happy",
                "configuration-type-id": 65,
                "configuration-type-name": "Managed Server",
                "configuration-type-kind": "server",
                "configuration-status-id": 29,
                "configuration-status-name": "Active",
                "manufacturer-id": 60,
                "manufacturer-name": "Dell",
                "model-id": 3,
                "model-name": "Latitude E7470",
                "operating-system-id": 4,
                "operating-system-name": "Windows 10",
                "location-id": null,
                "location-name": null,
                "archived": false
              },
              "relationships": {
                "configuration-interfaces": {
                  "data": [
                    {
                      "id": "68",
                      "type": "configuration-interfaces"
                    },
                    {
                      "id": "78",
                      "type": "configuration-interfaces"
                    }
                  ]
                }
              }
            },
            {
              "id": "456",
              "type": "configurations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://mycompany.itglue.com/2/configurations/456",
                "name": "HF-DET-SW01",
                "hostname": null,
                "primary-ip": "10.10.2.254",
                "mac-address": null,
                "serial-number": "FR554H",
                "asset-tag": "3e23e",
                "position": null,
                "installed-by": null,
                "purchased-by": null,
                "notes": null,
                "operating-system-notes": null,
                "warranty-expires-at": "2018-02-27",
                "mitp-device-expiration-date": null,
                "mitp-end-of-life-date": null,
                "installed-at": null,
                "purchased-at": null,
                "created-at": "2017-02-14T12:13:24.000Z",
                "updated-at": "2016-04-19T10:31:16.000Z",
                "organization-short-name": "happy",
                "configuration-type-id": 42,
                "configuration-type-name": "Switch",
                "configuration-type-kind": "switch",
                "configuration-status-id": 29,
                "configuration-status-name": "Active",
                "manufacturer-id": null,
                "manufacturer-name": null,
                "model-id": null,
                "model-name": null,
                "operating-system-id": null,
                "operating-system-name": null,
                "location-id": null,
                "location-name": null,
                "archived": true
              },
              "relationships": {
                "configuration-interfaces": {
                  "data": [
                    {
                      "id": "115",
                      "type": "configuration-interfaces"
                    },
                    {
                      "id": "116",
                      "type": "configuration-interfaces"
                    }
                  ]
                }
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/configurations endpoint (List all configurations for a particular organization)

        Returns a list of configurations for all organizations or for a specified organization.

        Example return value with the 'configuration_interfaces' parameter included:

        {
          "data": [
            {
              "id": "455",
              "type": "configurations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://mycompany.itglue.com/2/configurations/455",
                "name": "HF-SF-CJ452JK",
                "hostname": "HFSFCJ452JK",
                "primary-ip": "10.10.2.231",
                "mac-address": "18-5E-0F-ED-99-9J",
                "serial-number": "C03R3LT7THV8",
                "asset-tag": "BP6549",
                "position": null,
                "installed-by": null,
                "purchased-by": null,
                "notes": null,
                "operating-system-notes": null,
                "warranty-expires-at": "2018-05-05",
                "mitp-device-expiration-date": "2025-06-30",
                "mitp-end-of-life-date": "2026-12-31",
                "installed-at": "2010-05-20",
                "purchased-at": "2010-05-05",
                "created-at": "2016-09-14T18:15:28.000Z",
                "updated-at": "2016-09-29T20:55:16.000Z",
                "organization-short-name": "happy",
                "configuration-type-id": 65,
                "configuration-type-name": "Managed Server",
                "configuration-type-kind": "server",
                "configuration-status-id": 29,
                "configuration-status-name": "Active",
                "manufacturer-id": 60,
                "manufacturer-name": "Dell",
                "model-id": 3,
                "model-name": "Latitude E7470",
                "operating-system-id": 4,
                "operating-system-name": "Windows 10",
                "location-id": null,
                "location-name": null,
                "archived": false
              },
              "relationships": {
                "configuration-interfaces": {
                  "data": [
                    {
                      "id": "68",
                      "type": "configuration-interfaces"
                    },
                    {
                      "id": "78",
                      "type": "configuration-interfaces"
                    }
                  ]
                }
              }
            },
            {
              "id": "456",
              "type": "configurations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://mycompany.itglue.com/2/configurations/456",
                "name": "HF-DET-SW01",
                "hostname": null,
                "primary-ip": "10.10.2.254",
                "mac-address": null,
                "serial-number": "FR554H",
                "asset-tag": "3e23e",
                "position": null,
                "installed-by": null,
                "purchased-by": null,
                "notes": null,
                "operating-system-notes": null,
                "warranty-expires-at": "2018-02-27",
                "mitp-device-expiration-date": null,
                "mitp-end-of-life-date": null,
                "installed-at": null,
                "purchased-at": null,
                "created-at": "2017-02-14T12:13:24.000Z",
                "updated-at": "2016-04-19T10:31:16.000Z",
                "organization-short-name": "happy",
                "configuration-type-id": 42,
                "configuration-type-name": "Switch",
                "configuration-type-kind": "switch",
                "configuration-status-id": 29,
                "configuration-status-name": "Active",
                "manufacturer-id": null,
                "manufacturer-name": null,
                "model-id": null,
                "model-name": null,
                "operating-system-id": null,
                "operating-system-name": null,
                "location-id": null,
                "location-name": null,
                "archived": true
              },
              "relationships": {
                "configuration-interfaces": {
                  "data": [
                    {
                      "id": "115",
                      "type": "configuration-interfaces"
                    },
                    {
                      "id": "116",
                      "type": "configuration-interfaces"
                    }
                  ]
                }
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /configurations/{id} endpoint (Retrieve a configuration)

        Returns the details of an existing configuration.

        The following example demonstrates a return value for a request with the 'rmm_records', 'configuration_interfaces', and 'attachments' parameters included:

        {
          "data": {
            "id": "455",
            "type": "configurations",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "https://mycompany.itglue.com/2/configurations/455",
              "name": "HF-SF-CJ452JK",
              "hostname": "HFSFCJ452JK",
              "primary-ip": "10.10.2.231",
              "mac-address": "18-5E-0F-ED-99-9J",
              "serial-number": "C03R3LT7THV8",
              "asset-tag": "BP6549",
              "position": null,
              "installed-by": null,
              "purchased-by": null,
              "notes": null,
              "operating-system-notes": null,
              "warranty-expires-at": "2018-05-05",
              "mitp-device-expiration-date": "2025-06-30",
              "mitp-end-of-life-date": "2026-12-31",
              "installed-at": "2010-05-20",
              "purchased-at": "2010-05-05",
              "created-at": "2016-09-14T18:15:28.000Z",
              "updated-at": "2016-09-29T20:55:16.000Z",
              "organization-short-name": "happy",
              "configuration-type-id": 65,
              "configuration-type-name": "Managed Server",
              "configuration-type-kind": "server",
              "configuration-status-id": 29,
              "configuration-status-name": "Active",
              "manufacturer-id": 60,
              "manufacturer-name": "Dell",
              "model-id": 3,
              "model-name": "Latitude E7470",
              "operating-system-id": 4,
              "operating-system-name": "Windows 10",
              "location-id": null,
              "location-name": null,
              "archived": true
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "11296",
                    "type": "attachments"
                  }
                ]
              },
              "configuration-interfaces": {
                "data": [
                  {
                    "id": "68",
                    "type": "configuration-interfaces"
                  },
                  {
                    "id": "78",
                    "type": "configuration-interfaces"
                  }
                ],
                "rmm-records": {
                  "data": [
                    {
                      "id": "1",
                      "type": "rmm-records"
                    }
                  ]
                }
              }
            },
            "included": [
              {
                "id": "11296",
                "type": "attachments",
                "attributes": {
                  "name": "HP_MSA_2040_Storage_Quickspecs.pdf",
                  "attachment-file-name": "HP_MSA_2040_Storage_Quickspecs.pdf",
                  "attachment-content-type": "application/pdf",
                  "attachment-file-size": 314368,
                  "ext": "pdf",
                  "viewable": false,
                  "download-url": "http://example.com/attachments/11296",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              },
              {
                "id": "1",
                "type": "rmm-records",
                "attributes": {
                  "name": "HF-SF-CJ452JK",
                  "cpu": "Intel Core i5-6200U @ 2.30GHz",
                  "device-type": "Workstation",
                  "disks": [
                    {
                      "name": "C:",
                      "used": 33809235968,
                      "total": 984920096768
                    }
                  ],
                  "external-url": "RMM-URL-link to this configuration",
                  "hostname": "HFPSFCJ452JK",
                  "ip-addresses": [
                    "10.10.2.231"
                  ],
                  "last-login-user": "root",
                  "last-reboot": "2017-02-10T01:33:04.000Z",
                  "last-seen-online": "2017-03-10T18:44:10.000Z",
                  "mac-addresses": [
                    "00-00-00-00-00-00",
                    "00-00-00-00-00-01",
                    "00-00-00-00-00-02",
                  ],
                  "manufacturer-name": "Dell Inc.",
                  "memory-total": 8494514176,
                  "manufacturer-model-name": "Latitude E7470",
                  "ms-office-version": null,
                  "operating-system": "Windows 10",
                  "patches-applied": null,
                  "patches-total": null,
                  "serial-number": "C03R3LT7THV8"
                },
                "relationships": {
                  "configuration": {
                    "data": {
                      "id": "455",
                      "type": "configurations"
                    }
                  }
                }
              }
            ]
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueConfiguration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/configurations/{id} endpoint (Retrieve a configuration for a particular organization)

        Returns the details of an existing configuration.

        The following example demonstrates a return value for a request with the 'rmm_records', 'configuration_interfaces', and 'attachments' parameters included:

        {
          "data": {
            "id": "455",
            "type": "configurations",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "https://mycompany.itglue.com/2/configurations/455",
              "name": "HF-SF-CJ452JK",
              "hostname": "HFSFCJ452JK",
              "primary-ip": "10.10.2.231",
              "mac-address": "18-5E-0F-ED-99-9J",
              "serial-number": "C03R3LT7THV8",
              "asset-tag": "BP6549",
              "position": null,
              "installed-by": null,
              "purchased-by": null,
              "notes": null,
              "operating-system-notes": null,
              "warranty-expires-at": "2018-05-05",
              "mitp-device-expiration-date": "2025-06-30",
              "mitp-end-of-life-date": "2026-12-31",
              "installed-at": "2010-05-20",
              "purchased-at": "2010-05-05",
              "created-at": "2016-09-14T18:15:28.000Z",
              "updated-at": "2016-09-29T20:55:16.000Z",
              "organization-short-name": "happy",
              "configuration-type-id": 65,
              "configuration-type-name": "Managed Server",
              "configuration-type-kind": "server",
              "configuration-status-id": 29,
              "configuration-status-name": "Active",
              "manufacturer-id": 60,
              "manufacturer-name": "Dell",
              "model-id": 3,
              "model-name": "Latitude E7470",
              "operating-system-id": 4,
              "operating-system-name": "Windows 10",
              "location-id": null,
              "location-name": null,
              "archived": true
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "11296",
                    "type": "attachments"
                  }
                ]
              },
              "configuration-interfaces": {
                "data": [
                  {
                    "id": "68",
                    "type": "configuration-interfaces"
                  },
                  {
                    "id": "78",
                    "type": "configuration-interfaces"
                  }
                ],
                "rmm-records": {
                  "data": [
                    {
                      "id": "1",
                      "type": "rmm-records"
                    }
                  ]
                }
              }
            },
            "included": [
              {
                "id": "11296",
                "type": "attachments",
                "attributes": {
                  "name": "HP_MSA_2040_Storage_Quickspecs.pdf",
                  "attachment-file-name": "HP_MSA_2040_Storage_Quickspecs.pdf",
                  "attachment-content-type": "application/pdf",
                  "attachment-file-size": 314368,
                  "ext": "pdf",
                  "viewable": false,
                  "download-url": "http://example.com/attachments/11296",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              },
              {
                "id": "1",
                "type": "rmm-records",
                "attributes": {
                  "name": "HF-SF-CJ452JK",
                  "cpu": "Intel Core i5-6200U @ 2.30GHz",
                  "device-type": "Workstation",
                  "disks": [
                    {
                      "name": "C:",
                      "used": 33809235968,
                      "total": 984920096768
                    }
                  ],
                  "external-url": "RMM-URL-link to this configuration",
                  "hostname": "HFPSFCJ452JK",
                  "ip-addresses": [
                    "10.10.2.231"
                  ],
                  "last-login-user": "root",
                  "last-reboot": "2017-02-10T01:33:04.000Z",
                  "last-seen-online": "2017-03-10T18:44:10.000Z",
                  "mac-addresses": [
                    "00-00-00-00-00-00",
                    "00-00-00-00-00-01",
                    "00-00-00-00-00-02",
                  ],
                  "manufacturer-name": "Dell Inc.",
                  "memory-total": 8494514176,
                  "manufacturer-model-name": "Latitude E7470",
                  "ms-office-version": null,
                  "operating-system": "Windows 10",
                  "patches-applied": null,
                  "patches-total": null,
                  "serial-number": "C03R3LT7THV8"
                },
                "relationships": {
                  "configuration": {
                    "data": {
                      "id": "455",
                      "type": "configurations"
                    }
                  }
                }
              }
            ]
          }
        }

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterAssetTag
        Notes: Comma separated values

    .PARAMETER FilterConfigurationStatusId
        Notes: Comma separated values

    .PARAMETER FilterConfigurationTypeId
        Notes: Comma separated values

    .PARAMETER FilterContactId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMacAddress
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRmmId
        Notes: This must be accompanied by the filter for rmm_integration_type

        Notes: Comma separated values

    .PARAMETER FilterRmmIntegrationType
        Notes: Comma separated values

        Allowed values:
        'addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x'

    .PARAMETER FilterSerialNumber
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'configuration_interfaces', 'rmm_records', 'passwords', 'attachments', 'tickets', 'dnet_fa_remote_assets', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'configuration_interfaces', 'rmm_records', 'passwords', 'attachments', 'tickets', 'dnet_fa_remote_assets', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueConfiguration

        Returns the result of the /configurations endpoint

    .EXAMPLE
        Get-ITGlueConfiguration -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /configurations endpoint

    .EXAMPLE
        Get-ITGlueConfiguration -AllResults

        Returns every item from the /configurations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueConfiguration -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/configurations endpoint

    .EXAMPLE
        Get-ITGlueConfiguration -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/configurations endpoint

    .EXAMPLE
        Get-ITGlueConfiguration -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/configurations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueConfiguration -Id 12345

        Returns the result of the /configurations/{id} endpoint

    .EXAMPLE
        Get-ITGlueConfiguration -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/configurations/{id} endpoint

    .NOTES
        Endpoint : GET /configurations
        Endpoint : GET /organizations/{organization_id}/relationships/configurations
        Endpoint : GET /configurations/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/configurations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Configurations/Get-ITGlueConfiguration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterAssetTag,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterConfigurationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterConfigurationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterMacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterRmmId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x')]
        [string]$FilterRmmIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterSerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('adapters_resources', 'configuration_interfaces', 'rmm_records', 'passwords', 'attachments', 'tickets', 'dnet_fa_remote_assets', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Configurations\Get-ITGlueConfiguration.ps1' 830
#Region '.\Public\Configurations\New-ITGlueConfiguration.ps1' -1

function New-ITGlueConfiguration {
<#
    .SYNOPSIS
        Create a configuration / Create a configuration for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueConfiguration cmdlet invokes the POST method of the /configurations endpoint (Create a configuration)

        Creates a configuration under the organization specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple configurations to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configurations",
            "attributes": {
              "name": "HF-DET-SW01",
              "configuration-type-id": 22,
              "configuration-status-id": 2,
              "manufacturer-id": 49,
              "model-id": 6,
              "operating-system-id": 11,
              "location-id": 126
            },
            "relationships": {
              "configuration_interfaces": {
                "data": [
                  {
                    "type": "configuration_interfaces",
                    "attributes": {
                      "name": "Ethernet",
                      "ip-address": "10.10.2.254"
                    }
                  }
                ]
              }
            }
          }
        }

        To create multiple configurations, the JSON object will look something like:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "configurations",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueConfiguration cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/configurations endpoint (Create a configuration for a particular organization)

        Creates a configuration under the organization specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple configurations to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configurations",
            "attributes": {
              "name": "HF-DET-SW01",
              "configuration-type-id": 22,
              "configuration-status-id": 2,
              "manufacturer-id": 49,
              "model-id": 6,
              "operating-system-id": 11,
              "location-id": 126
            },
            "relationships": {
              "configuration_interfaces": {
                "data": [
                  {
                    "type": "configuration_interfaces",
                    "attributes": {
                      "name": "Ethernet",
                      "ip-address": "10.10.2.254"
                    }
                  }
                ]
              }
            }
          }
        }

        To create multiple configurations, the JSON object will look something like:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "configurations",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configurations
        - attributes (object):
          - archived (boolean)
          - asset_tag (string)
          - configuration_status_id (integer)
          - configuration_type_id (integer)
          - contact_id (integer)
          - default_gateway (string)
          - hostname (string)
          - id (integer) - Required identifier for bulk updates
          - installed_at (string)
          - installed_by (string)
          - location_id (integer)
          - mac_address (string) - 17 Character limit
          - manufacturer_id (integer)
          - mitp_device_expiration_date (string)
          - mitp_end_of_life_date (string)
          - model_id (integer)
          - name (string)
          - notes (string)
          - operating_system_id (integer)
          - operating_system_notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - position (string)
          - primary_ip (string) - IP4 and IP6 are supported
          - purchased_at (string)
          - purchased_by (string)
          - restricted (boolean)
          - serial_number (string)
          - warranty_expires_at (string)

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueConfiguration -Data @{} -WhatIf

        Shows the POST request to the /configurations endpoint without sending it

    .EXAMPLE
        New-ITGlueConfiguration -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/configurations endpoint without sending it

    .NOTES
        Endpoint : POST /configurations
        Endpoint : POST /organizations/{organization_id}/relationships/configurations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Configurations/New-ITGlueConfiguration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Configurations\New-ITGlueConfiguration.ps1' 231
#Region '.\Public\Configurations\Remove-ITGlueConfiguration.ps1' -1

function Remove-ITGlueConfiguration {
<#
    .SYNOPSIS
        Delete multiple configurations / Delete multiple configurations for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueConfiguration cmdlet invokes the DELETE method of the /configurations endpoint (Delete multiple configurations)

        Deletes one or more specified configurations. Returns the deleted configurations and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {
                  "id": 2
              }
            },
            {
              "type": "configurations",
              "attributes": {
                  "id": 4
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Remove-ITGlueConfiguration cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/configurations endpoint (Delete multiple configurations for a particular organization)

        Deletes one or more specified configurations. Returns the deleted configurations and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {
                  "id": 2
              }
            },
            {
              "type": "configurations",
              "attributes": {
                  "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configurations
        - attributes (object):
          - id (integer)

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterAssetTag
        Notes: Comma separated values

    .PARAMETER FilterConfigurationStatusId
        Notes: Comma separated values

    .PARAMETER FilterConfigurationTypeId
        Notes: Comma separated values

    .PARAMETER FilterContactId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMacAddress
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRmmId
        Notes: This must be accompanied by the filter for rmm_integration_type

        Notes: Comma separated values

    .PARAMETER FilterRmmIntegrationType
        Notes: Comma separated values

        Allowed values:
        'addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x'

    .PARAMETER FilterSerialNumber
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        The IDs of the configurations to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueConfiguration -Data @{} -WhatIf

        Shows the DELETE request to the /configurations endpoint without sending it

    .EXAMPLE
        Remove-ITGlueConfiguration -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/configurations endpoint without sending it

    .NOTES
        Endpoint : DELETE /configurations
        Endpoint : DELETE /organizations/{organization_id}/relationships/configurations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Configurations/Remove-ITGlueConfiguration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterAssetTag,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterConfigurationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterConfigurationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterMacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterRmmId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x')]
        [string]$FilterRmmIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterSerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64[]]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'configurations'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
            default {
                $ResourceUri = "/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'Id' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'configurations'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Configurations\Remove-ITGlueConfiguration.ps1' 279
#Region '.\Public\Configurations\Set-ITGlueConfiguration.ps1' -1

function Set-ITGlueConfiguration {
<#
    .SYNOPSIS
        Update multiple configurations / Update a configuration / Update a configuration for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueConfiguration cmdlet invokes the PATCH method of the /configurations endpoint (Update multiple configurations)

        Updates a list of items, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Unprocessable Entity error if any relationships are present in the request. Returns 422 Unprocessable Entity error if trying to update an externally synced record on attributes other than: archived, asset_tag, notes, purchased_at, restricted, serial_number, warranty_expires_at, mitp_device_expiration_date, mitp_end_of_life_date

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "configurations",
              "attributes": {
                "id": "456",
                "location-id": 126
              }
            },
            {
              "type": "configurations",
              "attributes": {
                "id": "455",
                "location-id": 126
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueConfiguration cmdlet invokes the PATCH method of the /configurations/{id} endpoint (Update a configuration)

        Updates the details of an existing configuration. Returns 422 Unprocessable Entity error if any relationships are present in the request. Returns 422 Unprocessable Entity error if trying to update an externally synced record on attributes other than: archived, asset_tag, notes, purchased_at, restricted, serial_number, warranty_expires_at, mitp_device_expiration_date, mitp_end_of_life_date

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configurations",
            "attributes": {
              "name": "HF-SF-SW01",
              "hostname": "HFSFSW01",
              "location-id": 126
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueConfiguration cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/configurations/{id} endpoint (Update a configuration for a particular organization)

        Updates the details of an existing configuration. Returns 422 Unprocessable Entity error if any relationships are present in the request. Returns 422 Unprocessable Entity error if trying to update an externally synced record on attributes other than: archived, asset_tag, notes, purchased_at, restricted, serial_number, warranty_expires_at, mitp_device_expiration_date, mitp_end_of_life_date

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configurations",
            "attributes": {
              "name": "HF-SF-SW01",
              "hostname": "HFSFSW01",
              "location-id": 126
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configurations
        - attributes (object):
          - archived (boolean)
          - asset_tag (string)
          - configuration_status_id (integer)
          - configuration_type_id (integer)
          - contact_id (integer)
          - default_gateway (string)
          - hostname (string)
          - id (integer) - Required identifier for bulk updates
          - installed_at (string)
          - installed_by (string)
          - location_id (integer)
          - mac_address (string) - 17 Character limit
          - manufacturer_id (integer)
          - mitp_device_expiration_date (string)
          - mitp_end_of_life_date (string)
          - model_id (integer)
          - name (string)
          - notes (string)
          - operating_system_id (integer)
          - operating_system_notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - position (string)
          - primary_ip (string) - IP4 and IP6 are supported
          - purchased_at (string)
          - purchased_by (string)
          - restricted (boolean)
          - serial_number (string)
          - warranty_expires_at (string)

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterAssetTag
        Notes: Comma separated values

    .PARAMETER FilterConfigurationStatusId
        Notes: Comma separated values

    .PARAMETER FilterConfigurationTypeId
        Notes: Comma separated values

    .PARAMETER FilterContactId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMacAddress
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRmmId
        Notes: This must be accompanied by the filter for rmm_integration_type

        Notes: Comma separated values

    .PARAMETER FilterRmmIntegrationType
        Notes: Comma separated values

        Allowed values:
        'addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x'

    .PARAMETER FilterSerialNumber
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueConfiguration -Data @{} -WhatIf

        Shows the PATCH request to the /configurations endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfiguration -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configurations/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueConfiguration -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/configurations/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /configurations
        Endpoint : PATCH /configurations/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/configurations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Configurations/Set-ITGlueConfiguration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterAssetTag,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterConfigurationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterConfigurationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterContactId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterMacAddress,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterRmmId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('addigy', 'aem', 'atera', 'auvik', 'managed-workplace', 'continuum', 'jamf-pro', 'kaseya-vsa', 'automate', 'log-me-in', 'msp-rmm', 'meraki', 'msp-n-central', 'ninja-rmm', 'panorama9', 'pulseway-rmm', 'syncro', 'watchman-monitoring', 'office365', 'vsa-x')]
        [string]$FilterRmmIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterSerialNumber,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/configurations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/configurations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/configurations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterAssetTag' = 'filter[asset_tag]'; 'FilterConfigurationStatusId' = 'filter[configuration_status_id]'; 'FilterConfigurationTypeId' = 'filter[configuration_type_id]'; 'FilterContactId' = 'filter[contact_id]'; 'FilterId' = 'filter[id]'; 'FilterMacAddress' = 'filter[mac_address]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRmmId' = 'filter[rmm_id]'; 'FilterRmmIntegrationType' = 'filter[rmm_integration_type]'; 'FilterSerialNumber' = 'filter[serial_number]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Configurations\Set-ITGlueConfiguration.ps1' 312
#Region '.\Public\ConfigurationStatuses\Get-ITGlueConfigurationStatus.ps1' -1

function Get-ITGlueConfigurationStatus {
<#
    .SYNOPSIS
        List all configuration statuses / Retrieve a configuration status

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueConfigurationStatus cmdlet invokes the GET method of the /configuration_statuses endpoint (List all configuration statuses)

        Returns a list of the configuration statuses in your account.

        Example return value:

        {
          "data": [
            {
              "id": "29",
              "type": "configuration-statuses",
              "attributes": {
                "name": "Active",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "30",
              "type": "configuration-statuses",
              "attributes": {
                "name": "Active (Not in Labtech)",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "31",
              "type": "configuration-statuses",
              "attributes": {
                "name": "Inactive",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueConfigurationStatus cmdlet invokes the GET method of the /configuration_statuses/{id} endpoint (Retrieve a configuration status)

        Returns the details of an existing configuration status.

        Example return value:

        {
          "data": {
            "id": "29",
            "type": "configuration-statuses",
            "attributes": {
              "name": "Active",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueConfigurationStatus

        Returns the result of the /configuration_statuses endpoint

    .EXAMPLE
        Get-ITGlueConfigurationStatus -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /configuration_statuses endpoint

    .EXAMPLE
        Get-ITGlueConfigurationStatus -AllResults

        Returns every item from the /configuration_statuses endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueConfigurationStatus -Id 12345

        Returns the result of the /configuration_statuses/{id} endpoint

    .NOTES
        Endpoint : GET /configuration_statuses
        Endpoint : GET /configuration_statuses/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationStatuses/Get-ITGlueConfigurationStatus.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/configuration_statuses/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/configuration_statuses"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\ConfigurationStatuses\Get-ITGlueConfigurationStatus.ps1' 192
#Region '.\Public\ConfigurationStatuses\New-ITGlueConfigurationStatus.ps1' -1

function New-ITGlueConfigurationStatus {
<#
    .SYNOPSIS
        Create a configuration status

    .DESCRIPTION
        The New-ITGlueConfigurationStatus cmdlet invokes the POST method of the /configuration_statuses endpoint (Create a configuration status)

        Creates a new configuration status in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-statuses",
            "attributes": {
              "name": "Active"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_statuses
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueConfigurationStatus -Data @{} -WhatIf

        Shows the POST request to the /configuration_statuses endpoint without sending it

    .NOTES
        Endpoint : POST /configuration_statuses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationStatuses/New-ITGlueConfigurationStatus.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/configuration_statuses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationStatuses\New-ITGlueConfigurationStatus.ps1' 95
#Region '.\Public\ConfigurationStatuses\Set-ITGlueConfigurationStatus.ps1' -1

function Set-ITGlueConfigurationStatus {
<#
    .SYNOPSIS
        Update a configuration status

    .DESCRIPTION
        The Set-ITGlueConfigurationStatus cmdlet invokes the PATCH method of the /configuration_statuses/{id} endpoint (Update a configuration status)

        Updates a configuration status in your account. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-statuses",
            "attributes": {
              "name": "Inactive in last 6 months"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_statuses
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueConfigurationStatus -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configuration_statuses/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /configuration_statuses/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationStatuses/Set-ITGlueConfigurationStatus.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/configuration_statuses/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationStatuses\Set-ITGlueConfigurationStatus.ps1' 102
#Region '.\Public\ConfigurationTypes\Get-ITGlueConfigurationType.ps1' -1

function Get-ITGlueConfigurationType {
<#
    .SYNOPSIS
        List all configuration types / Retrieve a configuration type

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueConfigurationType cmdlet invokes the GET method of the /configuration_types endpoint (List all configuration types)

        Returns a list of configuration types in your account.

        Example return value:

        {
          "data": [
            {
              "id": "42",
              "type": "configuration-types",
              "attributes": {
                "name": "Switch",
                "configurations-count": 0,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
            {
              "id": "43",
              "type": "configuration-types",
              "attributes": {
                "name": "Local Printer",
                "configurations-count": 0,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
            {
              "id": "44",
              "type": "configuration-types",
              "attributes": {
                "name": "UPS",
                "configurations-count": 0,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueConfigurationType cmdlet invokes the GET method of the /configuration_types/{id} endpoint (Retrieve a configuration type)

        Returns the details of an existing configuration type.

        Example return value:

        {
          "data": {
            "id": "42",
            "type": "configuration-types",
            "attributes": {
              "name": "Switch",
              "configurations-count": 0,
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueConfigurationType

        Returns the result of the /configuration_types endpoint

    .EXAMPLE
        Get-ITGlueConfigurationType -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /configuration_types endpoint

    .EXAMPLE
        Get-ITGlueConfigurationType -AllResults

        Returns every item from the /configuration_types endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueConfigurationType -Id 12345

        Returns the result of the /configuration_types/{id} endpoint

    .NOTES
        Endpoint : GET /configuration_types
        Endpoint : GET /configuration_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationTypes/Get-ITGlueConfigurationType.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/configuration_types/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/configuration_types"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\ConfigurationTypes\Get-ITGlueConfigurationType.ps1' 196
#Region '.\Public\ConfigurationTypes\New-ITGlueConfigurationType.ps1' -1

function New-ITGlueConfigurationType {
<#
    .SYNOPSIS
        Create a configuration type

    .DESCRIPTION
        The New-ITGlueConfigurationType cmdlet invokes the POST method of the /configuration_types endpoint (Create a configuration type)

        Creates a new configuration type in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-types",
            "attributes": {
              "name": "Power"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_types
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueConfigurationType -Data @{} -WhatIf

        Shows the POST request to the /configuration_types endpoint without sending it

    .NOTES
        Endpoint : POST /configuration_types

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationTypes/New-ITGlueConfigurationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/configuration_types"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationTypes\New-ITGlueConfigurationType.ps1' 95
#Region '.\Public\ConfigurationTypes\Remove-ITGlueConfigurationType.ps1' -1

function Remove-ITGlueConfigurationType {
<#
    .SYNOPSIS
        Delete the given configuration type

    .DESCRIPTION
        The Remove-ITGlueConfigurationType cmdlet invokes the DELETE method of the /configuration_types/{id} endpoint (Delete the given configuration type)

        Delete the given configuration type. Returns 204 if successful. Configuration types actively synced with an adapter cannot be deleted (423). Configuration types referenced by one or more configurations cannot be deleted (422); the error reports how many configurations still use the type.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueConfigurationType -Id 12345 -WhatIf

        Shows the DELETE request to the /configuration_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /configuration_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationTypes/Remove-ITGlueConfigurationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/configuration_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationTypes\Remove-ITGlueConfigurationType.ps1' 73
#Region '.\Public\ConfigurationTypes\Set-ITGlueConfigurationType.ps1' -1

function Set-ITGlueConfigurationType {
<#
    .SYNOPSIS
        Update a configuration type

    .DESCRIPTION
        The Set-ITGlueConfigurationType cmdlet invokes the PATCH method of the /configuration_types/{id} endpoint (Update a configuration type)

        Updates a configuration type in your account. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "configuration-types",
            "attributes": {
              "name": "Power"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - configuration_types
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueConfigurationType -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /configuration_types/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /configuration_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ConfigurationTypes/Set-ITGlueConfigurationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/configuration_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ConfigurationTypes\Set-ITGlueConfigurationType.ps1' 102
#Region '.\Public\Contacts\Get-ITGlueContact.ps1' -1

function Get-ITGlueContact {
<#
    .SYNOPSIS
        List all contacts in your account / List all contacts for a particular organization / Retrieve a contact / Retrieve a contact for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueContact cmdlet invokes the GET method of the /contacts endpoint (List all contacts in your account)

        Returns a list of contacts for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "72",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Robert Storts",
                "first-name": "Robert",
                "last-name": "Storts",
                "title": "Director of IT",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": null,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "robert@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155552156",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-2156"
                  },
                  {
                    "value": "8134890123",
                    "extension": null,
                    "primary": false,
                    "label-name": "Cell",
                    "label-type": "phone",
                    "formatted-value": "(813) 489-0123"
                  }
                ]
              }
            },
            {
              "id": "73",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "John Morgan",
                "first-name": "John",
                "last-name": "Morgan",
                "title": "VP Operations",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": true,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "john.morgan@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  },
                  {
                    "value": "john@home.com",
                    "primary": false,
                    "label-name": "Home"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155557673",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-7673"
                  }
                ]
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueContact cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/contacts endpoint (List all contacts for a particular organization)

        Returns a list of contacts for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "72",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Robert Storts",
                "first-name": "Robert",
                "last-name": "Storts",
                "title": "Director of IT",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": null,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "robert@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155552156",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-2156"
                  },
                  {
                    "value": "8134890123",
                    "extension": null,
                    "primary": false,
                    "label-name": "Cell",
                    "label-type": "phone",
                    "formatted-value": "(813) 489-0123"
                  }
                ]
              }
            },
            {
              "id": "73",
              "type": "contacts",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "John Morgan",
                "first-name": "John",
                "last-name": "Morgan",
                "title": "VP Operations",
                "contact-type-id": 24,
                "contact-type-name": "Approver",
                "location-id": null,
                "location-name": null,
                "important": true,
                "notes": null,
                "created-at": "2016-09-12T19:10:26.000Z",
                "updated-at": "2016-09-12T19:10:26.000Z",
                "contact-emails": [
                  {
                    "value": "john.morgan@happyfrog.itglue.com",
                    "primary": true,
                    "label-name": "Work"
                  },
                  {
                    "value": "john@home.com",
                    "primary": false,
                    "label-name": "Home"
                  }
                ],
                "contact-phones": [
                  {
                    "value": "4155557673",
                    "extension": null,
                    "primary": true,
                    "label-name": "Work",
                    "label-type": "phone",
                    "formatted-value": "(415) 555-7673"
                  }
                ]
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueContact cmdlet invokes the GET method of the /contacts/{id} endpoint (Retrieve a contact)

        Returns the details of an existing contact.

        With "version_id", the contact and its emails and phones are returned as they were at that version, and "live-version" is false. The version must be one of this contact's, and not its create version, or the response is a 404. Integrations and sync data are always live.

        "integrations.spanning" and "integrations.datto" are the contact's Spanning Backup and Datto SaaS Protection data, formatted as the IT Glue contact page renders them. Like the rest of "integrations" they are returned by this endpoint only, not by the contacts list, and they are null unless the request includes "resource_fields". Dates are in the requesting user's time zone. "indicator" is the status word a status dot is drawn for, and is null on fields that have none. A Spanning field's "group" is the backup it belongs to, null on the status row. "columns" is the contact page table's header row; Compare Data uses "compare-columns", which adds "Last Backup Status". Datto table rows are keyed by the entries of "compare-columns".

        "contact" inside "it-glue", "office365" and "network-glue" is what that source holds for the contact on its own, with no fallback to another source: one column each of Compare Data. A null or empty value means the source holds nothing. "office365.entra" is null unless the Office 365 adapter syncs enhanced Azure AD data. "office365.mailbox" is null unless the request includes "resource_fields", like "spanning" and "datto". "tickets-count" is null when the user may not list tickets.

        Every date under "integrations" is formatted as the IT Glue contact page renders it, so none of them need parsing. The three "network-glue.active-directory" dates, like "spanning" and "datto", are in the requesting user's time zone; a request authenticated by API key has no user and so renders them in UTC. The two "office365.entra" dates are the exception: they keep the offset Microsoft sent, which is UTC, and are never moved into the user's zone. This matches the Rails page, which treats that block the same way.

        Every email and phone, here and under "resolved-profile", carries "updated-at", "last-synced-at" and "adapter-name": the account's own name for the integration the value came from, "Network Glue" for one the directory holds, and null for one no integration syncs. The logos are not repeated per value; the block that names the same integration carries them. A contact's own row has both an "updated-at" and an "adapter-name" when an integration syncs it, so it is "adapter-name", not the pair of timestamps, that says where a value came from. An integration that has let go of the record names nothing, as though the row were the contact's own.

        "it-glue": {
          "contact": {
            "name": "Robert Storts",
            "title": "Director of IT",
            "emails": [
              {
                "value": "robert@happyfrog.itglue.com",
                "label": "Work Email",
                "updated-at": "2026-09-12T19:10:26.000Z",
                "last-synced-at": null,
                "adapter-name": null
              }
            ],
            "phones": [
              {
                "value": "4155552156",
                "formatted-value": "(415) 555-2156",
                "label": "Work Phone",
                "ext": null,
                "updated-at": "2026-09-12T19:10:26.000Z",
                "last-synced-at": null,
                "adapter-name": "Happy Frog ConnectWise"
              }
            ]
          }
        },
        "office365": {
          "adapter-name": "Happy Frog Microsoft 365",
          "logo": {
            "regular": "/developer/images/integration-logos/microsoft.png",
            "small": "/developer/images/integration-logos/microsoft-small.png"
          },
          "entra": { "status": "Active", "last-logon": "Oct 1, 2026", "last-password-change": "Aug 14, 2026" },
          "mailbox": { "usage": null, "aliases": [] },
          "contact": {
            "name": "Robert Storts",
            "title": "IT Director",
            "emails": [
              {
                "value": "robert@happyfrog.onmicrosoft.com",
                "label": "Email",
                "updated-at": null,
                "last-synced-at": "2026-09-28T08:00:00.000Z",
                "adapter-name": "Happy Frog Microsoft 365"
              }
            ],
            "phones": [
              {
                "value": "+14155552156",
                "formatted-value": "+1 (415) 555-2156",
                "label": "Mobile Phone",
                "ext": null,
                "updated-at": null,
                "last-synced-at": "2026-09-28T08:00:00.000Z",
                "adapter-name": "Happy Frog Microsoft 365"
              }
            ]
          }
        },
        "network-glue": {
          "active-directory": {
            "status": "Active",
            "last-logon": "Oct 1, 2026",
            "last-password-reset": "Aug 14, 2026",
            "password-expires": "Dec 30, 2026"
          },
          "contact": { "name": "Robert Storts", "title": null, "email": "rstorts@happyfrog.local", "phones": [] }
        }

        "synced-with-items", "adapter-capabilities" and "network-glue-sync" drive the Synced With header and sync panel, and are returned by this endpoint only. Each item's "status" is "error", "disabled", "pull_pending" or "enabled", in that order of precedence. "adapter-capabilities" says, per adapters resource id, which sync actions the signed-in user may use, with every condition the IT Glue sync panel checks already applied; the flags are false and "manage-url" (the Manage link into the integration) is null on API key requests. All three blocks are null for My Glue users. "sync-disabled" and "has-sync-data" are returned by the contacts list too.

        "spanning": {
          "title": "Spanning Backup for Microsoft 365",
          "origin": "Microsoft 365",
          "fields": [
            { "name": "Spanning Status", "value": "Protected", "indicator": null, "group": null },
            { "name": "Mail Backup Status", "value": "Successful", "indicator": "successful", "group": "Mail Backup" },
            { "name": "Last Mail Backup", "value": "Aug 1, 2026 - 4:30 pm", "indicator": null, "group": "Mail Backup" },
            { "name": "Total Mail Size", "value": "8.4 GB", "indicator": null, "group": "Mail Backup" }
          ]
        },
        "datto": {
          "title": "Datto SaaS Protection Backup Information",
          "fields": [
            { "name": "Product Type", "value": "Microsoft 365", "indicator": null },
            { "name": "Protection Status", "value": "Protected", "indicator": "protected" },
            { "name": "Mail Backup Size", "value": "Not Applicable", "indicator": null }
          ],
          "table": {
            "name": "Backup Data By App",
            "columns": ["Microsoft 365 Service", "Last Backup Date"],
            "compare-columns": ["Microsoft 365 Service", "Last Backup Date", "Last Backup Status"],
            "rows": [
              {
                "Microsoft 365 Service": "Microsoft Exchange",
                "Last Backup Date": "Aug 1, 2026 - 4:30 pm",
                "Last Backup Status": "Protected"
              }
            ]
          }
        }

        Example return value:

        {
          "data": {
            "id": "72",
            "type": "contacts",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "Robert Storts",
              "first-name": "Robert",
              "last-name": "Storts",
              "title": "Director of IT",
              "contact-type-id": 24,
              "contact-type-name": "Approver",
              "location-id": null,
              "location-name": null,
              "important": null,
              "notes": null,
              "created-at": "2016-09-12T19:10:26.000Z",
              "updated-at": "2016-09-12T19:10:26.000Z",
              "contact-emails": [
                {
                  "value": "robert@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "4155552156",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work",
                  "label-type": "phone",
                  "formatted-value": "(415) 555-2156"
                },
                {
                  "value": "8134890123",
                  "extension": null,
                  "primary": false,
                  "label-name": "Cell",
                  "label-type": "phone",
                  "formatted-value": "(813) 489-0123"
                }
              ],
              "sync-disabled": false,
              "has-sync-data": true,
              "synced-with-items": [
                {
                  "id": 91,
                  "name": "Spanning",
                  "full-name": "Spanning Backup",
                  "status": "enabled",
                  "orphaned": false,
                  "adapter-active": true,
                  "last-pulled-at": "2026-09-28T09:00:00.000Z",
                  "pending-push": false,
                  "pushed": true,
                  "logo": {
                    "regular": "/developer/images/integration-logos/connect_wise.png",
                    "small": "/developer/images/integration-logos/connect_wise-small.png"
                  }
                },
                {
                  "id": null,
                  "name": "Network Glue",
                  "status": "enabled",
                  "logo": null
                }
              ],
              "adapter-capabilities": {
                "91": {
                  "can-compare": true,
                  "can-pull-single-resource": true,
                  "can-toggle-sync": false,
                  "manage-url": null
                }
              },
              "network-glue-sync": {
                "last-synced-at": "2026-09-28T08:00:00.000Z",
                "orphaned": false
              }
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "1",
                    "type": "attachments"
                  }
                ]
              }
            },
            "included": [
              {
                "id": "1",
                "type": "attachments",
                "attributes": {
                  "name": "xxx.txt",
                  "attachment-file-name": "xxx.txt",
                  "attachment-content-type": "text/x-ruby-script",
                  "attachment-file-size": 314368,
                  "ext": "txt",
                  "viewable": true,
                  "download-url": "/download/url",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              }
            ]
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueContact cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Retrieve a contact for a particular organization)

        Returns the details of an existing contact.

        With "version_id", the contact and its emails and phones are returned as they were at that version, and "live-version" is false. The version must be one of this contact's, and not its create version, or the response is a 404. Integrations and sync data are always live.

        "integrations.spanning" and "integrations.datto" are the contact's Spanning Backup and Datto SaaS Protection data, formatted as the IT Glue contact page renders them. Like the rest of "integrations" they are returned by this endpoint only, not by the contacts list, and they are null unless the request includes "resource_fields". Dates are in the requesting user's time zone. "indicator" is the status word a status dot is drawn for, and is null on fields that have none. A Spanning field's "group" is the backup it belongs to, null on the status row. "columns" is the contact page table's header row; Compare Data uses "compare-columns", which adds "Last Backup Status". Datto table rows are keyed by the entries of "compare-columns".

        "contact" inside "it-glue", "office365" and "network-glue" is what that source holds for the contact on its own, with no fallback to another source: one column each of Compare Data. A null or empty value means the source holds nothing. "office365.entra" is null unless the Office 365 adapter syncs enhanced Azure AD data. "office365.mailbox" is null unless the request includes "resource_fields", like "spanning" and "datto". "tickets-count" is null when the user may not list tickets.

        Every date under "integrations" is formatted as the IT Glue contact page renders it, so none of them need parsing. The three "network-glue.active-directory" dates, like "spanning" and "datto", are in the requesting user's time zone; a request authenticated by API key has no user and so renders them in UTC. The two "office365.entra" dates are the exception: they keep the offset Microsoft sent, which is UTC, and are never moved into the user's zone. This matches the Rails page, which treats that block the same way.

        Every email and phone, here and under "resolved-profile", carries "updated-at", "last-synced-at" and "adapter-name": the account's own name for the integration the value came from, "Network Glue" for one the directory holds, and null for one no integration syncs. The logos are not repeated per value; the block that names the same integration carries them. A contact's own row has both an "updated-at" and an "adapter-name" when an integration syncs it, so it is "adapter-name", not the pair of timestamps, that says where a value came from. An integration that has let go of the record names nothing, as though the row were the contact's own.

        "it-glue": {
          "contact": {
            "name": "Robert Storts",
            "title": "Director of IT",
            "emails": [
              {
                "value": "robert@happyfrog.itglue.com",
                "label": "Work Email",
                "updated-at": "2026-09-12T19:10:26.000Z",
                "last-synced-at": null,
                "adapter-name": null
              }
            ],
            "phones": [
              {
                "value": "4155552156",
                "formatted-value": "(415) 555-2156",
                "label": "Work Phone",
                "ext": null,
                "updated-at": "2026-09-12T19:10:26.000Z",
                "last-synced-at": null,
                "adapter-name": "Happy Frog ConnectWise"
              }
            ]
          }
        },
        "office365": {
          "adapter-name": "Happy Frog Microsoft 365",
          "logo": {
            "regular": "/developer/images/integration-logos/microsoft.png",
            "small": "/developer/images/integration-logos/microsoft-small.png"
          },
          "entra": { "status": "Active", "last-logon": "Oct 1, 2026", "last-password-change": "Aug 14, 2026" },
          "mailbox": { "usage": null, "aliases": [] },
          "contact": {
            "name": "Robert Storts",
            "title": "IT Director",
            "emails": [
              {
                "value": "robert@happyfrog.onmicrosoft.com",
                "label": "Email",
                "updated-at": null,
                "last-synced-at": "2026-09-28T08:00:00.000Z",
                "adapter-name": "Happy Frog Microsoft 365"
              }
            ],
            "phones": [
              {
                "value": "+14155552156",
                "formatted-value": "+1 (415) 555-2156",
                "label": "Mobile Phone",
                "ext": null,
                "updated-at": null,
                "last-synced-at": "2026-09-28T08:00:00.000Z",
                "adapter-name": "Happy Frog Microsoft 365"
              }
            ]
          }
        },
        "network-glue": {
          "active-directory": {
            "status": "Active",
            "last-logon": "Oct 1, 2026",
            "last-password-reset": "Aug 14, 2026",
            "password-expires": "Dec 30, 2026"
          },
          "contact": { "name": "Robert Storts", "title": null, "email": "rstorts@happyfrog.local", "phones": [] }
        }

        "synced-with-items", "adapter-capabilities" and "network-glue-sync" drive the Synced With header and sync panel, and are returned by this endpoint only. Each item's "status" is "error", "disabled", "pull_pending" or "enabled", in that order of precedence. "adapter-capabilities" says, per adapters resource id, which sync actions the signed-in user may use, with every condition the IT Glue sync panel checks already applied; the flags are false and "manage-url" (the Manage link into the integration) is null on API key requests. All three blocks are null for My Glue users. "sync-disabled" and "has-sync-data" are returned by the contacts list too.

        "spanning": {
          "title": "Spanning Backup for Microsoft 365",
          "origin": "Microsoft 365",
          "fields": [
            { "name": "Spanning Status", "value": "Protected", "indicator": null, "group": null },
            { "name": "Mail Backup Status", "value": "Successful", "indicator": "successful", "group": "Mail Backup" },
            { "name": "Last Mail Backup", "value": "Aug 1, 2026 - 4:30 pm", "indicator": null, "group": "Mail Backup" },
            { "name": "Total Mail Size", "value": "8.4 GB", "indicator": null, "group": "Mail Backup" }
          ]
        },
        "datto": {
          "title": "Datto SaaS Protection Backup Information",
          "fields": [
            { "name": "Product Type", "value": "Microsoft 365", "indicator": null },
            { "name": "Protection Status", "value": "Protected", "indicator": "protected" },
            { "name": "Mail Backup Size", "value": "Not Applicable", "indicator": null }
          ],
          "table": {
            "name": "Backup Data By App",
            "columns": ["Microsoft 365 Service", "Last Backup Date"],
            "compare-columns": ["Microsoft 365 Service", "Last Backup Date", "Last Backup Status"],
            "rows": [
              {
                "Microsoft 365 Service": "Microsoft Exchange",
                "Last Backup Date": "Aug 1, 2026 - 4:30 pm",
                "Last Backup Status": "Protected"
              }
            ]
          }
        }

        Example return value:

        {
          "data": {
            "id": "72",
            "type": "contacts",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "Robert Storts",
              "first-name": "Robert",
              "last-name": "Storts",
              "title": "Director of IT",
              "contact-type-id": 24,
              "contact-type-name": "Approver",
              "location-id": null,
              "location-name": null,
              "important": null,
              "notes": null,
              "created-at": "2016-09-12T19:10:26.000Z",
              "updated-at": "2016-09-12T19:10:26.000Z",
              "contact-emails": [
                {
                  "value": "robert@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "4155552156",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work",
                  "label-type": "phone",
                  "formatted-value": "(415) 555-2156"
                },
                {
                  "value": "8134890123",
                  "extension": null,
                  "primary": false,
                  "label-name": "Cell",
                  "label-type": "phone",
                  "formatted-value": "(813) 489-0123"
                }
              ],
              "sync-disabled": false,
              "has-sync-data": true,
              "synced-with-items": [
                {
                  "id": 91,
                  "name": "Spanning",
                  "full-name": "Spanning Backup",
                  "status": "enabled",
                  "orphaned": false,
                  "adapter-active": true,
                  "last-pulled-at": "2026-09-28T09:00:00.000Z",
                  "pending-push": false,
                  "pushed": true,
                  "logo": {
                    "regular": "/developer/images/integration-logos/connect_wise.png",
                    "small": "/developer/images/integration-logos/connect_wise-small.png"
                  }
                },
                {
                  "id": null,
                  "name": "Network Glue",
                  "status": "enabled",
                  "logo": null
                }
              ],
              "adapter-capabilities": {
                "91": {
                  "can-compare": true,
                  "can-pull-single-resource": true,
                  "can-toggle-sync": false,
                  "manage-url": null
                }
              },
              "network-glue-sync": {
                "last-synced-at": "2026-09-28T08:00:00.000Z",
                "orphaned": false
              }
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "1",
                    "type": "attachments"
                  }
                ]
              }
            },
            "included": [
              {
                "id": "1",
                "type": "attachments",
                "attributes": {
                  "name": "xxx.txt",
                  "attachment-file-name": "xxx.txt",
                  "attachment-content-type": "text/x-ruby-script",
                  "attachment-file-size": 314368,
                  "ext": "txt",
                  "viewable": true,
                  "download-url": "/download/url",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              }
            ]
          }
        }

    .PARAMETER FilterContactTypeId
        Notes: Comma separated values

    .PARAMETER FilterFirstName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterImportant
        Notes: Comma separated values

    .PARAMETER FilterLastName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPrimaryEmail
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterTitle
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'first_name', 'last_name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER TrackView
        defaults to 'true'. 'false' skips the viewed activity log, for a second call made by the same page

    .PARAMETER VersionId
        Set the contact's version ID to return the contact as it was at that version

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueContact

        Returns the result of the /contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -AllResults

        Returns every item from the /contacts endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/contacts endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/contacts endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContact -Id 12345

        Returns the result of the /contacts/{id} endpoint

    .EXAMPLE
        Get-ITGlueContact -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/contacts/{id} endpoint

    .NOTES
        Endpoint : GET /contacts
        Endpoint : GET /organizations/{organization_id}/relationships/contacts
        Endpoint : GET /contacts/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Get-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterTitle,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('adapters_resources', 'adapters_resources_errors', 'location', 'passwords', 'attachments', 'tickets', 'distinct_remote_contacts', 'resource_fields', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('first_name', '-first_name', 'last_name', '-last_name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('track_view')]
        [bool]$TrackView,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('version_id')]
        [int64]$VersionId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id' -NameMap @{ 'TrackView' = 'track_view'; 'VersionId' = 'version_id' }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'TrackView' = 'track_view'; 'VersionId' = 'version_id' }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Contacts\Get-ITGlueContact.ps1' 936
#Region '.\Public\Contacts\New-ITGlueContact.ps1' -1

function New-ITGlueContact {
<#
    .SYNOPSIS
        Create a contact / Create a contact for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueContact cmdlet invokes the POST method of the /contacts endpoint (Create a contact)

        Creates a contact under the organization specified in the organization_id parameter. Returns the created object if successful. Use the nested relationships route to add multiple contacts to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "first-name": "Jackie",
              "last-name": "Tilds",
              "title": "Account Executive",
              "location-id": 795,
              "contact-emails": [
                {
                  "value": "jackie@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "3135552015",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work"
                },
                {
                  "value": "3134325679",
                  "extension": null,
                  "primary": false,
                  "label-name": "Home"
                }
              ]
            }
          }
        }

        To create multiple configurations, the JSON object will look something like:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "contacts",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueContact cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/contacts endpoint (Create a contact for a particular organization)

        Creates a contact under the organization specified in the organization_id parameter. Returns the created object if successful. Use the nested relationships route to add multiple contacts to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "first-name": "Jackie",
              "last-name": "Tilds",
              "title": "Account Executive",
              "location-id": 795,
              "contact-emails": [
                {
                  "value": "jackie@happyfrog.itglue.com",
                  "primary": true,
                  "label-name": "Work"
                }
              ],
              "contact-phones": [
                {
                  "value": "3135552015",
                  "extension": null,
                  "primary": true,
                  "label-name": "Work"
                },
                {
                  "value": "3134325679",
                  "extension": null,
                  "primary": false,
                  "label-name": "Home"
                }
              ]
            }
          }
        }

        To create multiple configurations, the JSON object will look something like:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "contacts",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contacts
        - attributes (object):
          - contact_type_id (integer)
          - first_name (string)
          - id (integer) - Required identifier for bulk updates
          - important (boolean)
          - last_name (string)
          - location_id (integer)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - restricted (boolean)
          - title (string)

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueContact -Data @{} -WhatIf

        Shows the POST request to the /contacts endpoint without sending it

    .EXAMPLE
        New-ITGlueContact -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/contacts endpoint without sending it

    .NOTES
        Endpoint : POST /contacts
        Endpoint : POST /organizations/{organization_id}/relationships/contacts

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/New-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Contacts\New-ITGlueContact.ps1' 223
#Region '.\Public\Contacts\New-ITGlueContactsCopy.ps1' -1

function New-ITGlueContactsCopy {
<#
    .SYNOPSIS
        Copy a contact

    .DESCRIPTION
        The New-ITGlueContactsCopy cmdlet invokes the POST method of the /contacts/{id}/copy endpoint (Copy a contact)

        Copies an existing contact, with its emails and phones, into one or more organizations. Works only with JWT authentication. Returns the created contacts if successful. A copy into another organization has no location. A restricted contact stays restricted, to the users and groups who can access the destination organization.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "organization-id": 12
            }
          }
        }

        or, to copy into several organizations:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "organization-ids": [12, 13]
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueContactsCopy -Id 12345 -WhatIf

        Shows the POST request to the /contacts/{id}/copy endpoint without sending it

    .NOTES
        Endpoint : POST /contacts/{id}/copy

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/New-ITGlueContactsCopy.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))/copy"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Contacts\New-ITGlueContactsCopy.ps1' 95
#Region '.\Public\Contacts\Remove-ITGlueContact.ps1' -1

function Remove-ITGlueContact {
<#
    .SYNOPSIS
        Delete multiple contacts / Delete multiple contacts for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueContact cmdlet invokes the DELETE method of the /contacts endpoint (Delete multiple contacts)

        Deletes one or more specified contacts. Returns the deleted contacts and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "contacts",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Remove-ITGlueContact cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/contacts endpoint (Delete multiple contacts for a particular organization)

        Deletes one or more specified contacts. Returns the deleted contacts and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "contacts",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contacts
        - attributes (object):
          - id (integer)

    .PARAMETER FilterContactTypeId
        Notes: Comma separated values

    .PARAMETER FilterFirstName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterImportant
        Notes: Comma separated values

    .PARAMETER FilterLastName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPrimaryEmail
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterTitle
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueContact -Data @{} -WhatIf

        Shows the DELETE request to the /contacts endpoint without sending it

    .EXAMPLE
        Remove-ITGlueContact -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/contacts endpoint without sending it

    .NOTES
        Endpoint : DELETE /contacts
        Endpoint : DELETE /organizations/{organization_id}/relationships/contacts

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterTitle,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Contacts\Remove-ITGlueContact.ps1' 226
#Region '.\Public\Contacts\Remove-ITGlueContactsById.ps1' -1

function Remove-ITGlueContactsById {
<#
    .SYNOPSIS
        Delete a contact

    .DESCRIPTION
        The Remove-ITGlueContactsById cmdlet invokes the DELETE method of the /contacts/{id} endpoint (Delete a contact)

        Destroys a single contact by its ID. Returns a 204 status code if successful, with no body - unlike DELETE /api/contacts below, which deletes several and returns them. The contact's own emails, phones, attachments, passwords, tags, related items and verification requests go with it. Configurations keep their rows and have contact_id nulled by a background job, so a configuration that referenced the contact is not deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueContactsById -Id 12345 -WhatIf

        Shows the DELETE request to the /contacts/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueContactsById.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Contacts\Remove-ITGlueContactsById.ps1' 73
#Region '.\Public\Contacts\Remove-ITGlueOrganizationsRelationshipsContactsById.ps1' -1

function Remove-ITGlueOrganizationsRelationshipsContactsById {
<#
    .SYNOPSIS
        Delete a contact for a particular organization

    .DESCRIPTION
        The Remove-ITGlueOrganizationsRelationshipsContactsById cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Delete a contact for a particular organization)

        Destroys a single contact by its ID. Returns a 204 status code if successful, with no body - unlike DELETE /api/contacts below, which deletes several and returns them. The contact's own emails, phones, attachments, passwords, tags, related items and verification requests go with it. Configurations keep their rows and have contact_id nulled by a background job, so a configuration that referenced the contact is not deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganizationsRelationshipsContactsById -OrganizationId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/contacts/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Remove-ITGlueOrganizationsRelationshipsContactsById.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Contacts\Remove-ITGlueOrganizationsRelationshipsContactsById.ps1' 81
#Region '.\Public\Contacts\Set-ITGlueContact.ps1' -1

function Set-ITGlueContact {
<#
    .SYNOPSIS
        Update multiple contacts / Update a contact / Update a contact for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueContact cmdlet invokes the PATCH method of the /contacts endpoint (Update multiple contacts)

        Updates a list of contacts, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "contacts",
              "attributes": {
                "id": 72,
                "location-id": 795,
                "location-name": "San Francisco - HQ"
              }
            },
            {
              "type": "contacts",
              "attributes": {
                "id": 73,
                "location-id": 795,
                "location-name": "San Francisco - HQ"
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueContact cmdlet invokes the PATCH method of the /contacts/{id} endpoint (Update a contact)

        Updates the details of an existing contact. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "location-id": 795,
              "location-name": "San Francisco - HQ"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueContact cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/contacts/{id} endpoint (Update a contact for a particular organization)

        Updates the details of an existing contact. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contacts",
            "attributes": {
              "location-id": 795,
              "location-name": "San Francisco - HQ"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contacts
        - attributes (object):
          - contact_type_id (integer)
          - first_name (string)
          - id (integer) - Required identifier for bulk updates
          - important (boolean)
          - last_name (string)
          - location_id (integer)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - restricted (boolean)
          - title (string)

    .PARAMETER FilterContactTypeId
        Notes: Comma separated values

    .PARAMETER FilterFirstName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterImportant
        Notes: Comma separated values

    .PARAMETER FilterLastName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPrimaryEmail
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterTitle
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueContact -Data @{} -WhatIf

        Shows the PATCH request to the /contacts endpoint without sending it

    .EXAMPLE
        Set-ITGlueContact -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /contacts/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueContact -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/contacts/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /contacts
        Endpoint : PATCH /contacts/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/contacts/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Contacts/Set-ITGlueContact.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterContactTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterFirstName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [bool]$FilterImportant,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterLastName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPrimaryEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterTitle,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/contacts/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/contacts"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterContactTypeId' = 'filter[contact_type_id]'; 'FilterFirstName' = 'filter[first_name]'; 'FilterId' = 'filter[id]'; 'FilterImportant' = 'filter[important]'; 'FilterLastName' = 'filter[last_name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPrimaryEmail' = 'filter[primary_email]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterTitle' = 'filter[title]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Contacts\Set-ITGlueContact.ps1' 263
#Region '.\Public\ContactTypes\Get-ITGlueContactType.ps1' -1

function Get-ITGlueContactType {
<#
    .SYNOPSIS
        List all contact types / Retrieve a contact type

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueContactType cmdlet invokes the GET method of the /contact_types endpoint (List all contact types)

        Returns a list of contact types in your account.

        Example return value:

        {
          "data": [
            {
              "id": "24",
              "type": "contact-types",
              "attributes": {
                "name": "Approver",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "25",
              "type": "contact-types",
              "attributes": {
                "name": "Champion",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "26",
              "type": "contact-types",
              "attributes": {
                "name": "Decision Maker",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueContactType cmdlet invokes the GET method of the /contact_types/{id} endpoint (Retrieve a contact type)

        Returns the details of an existing contact type.

        Example return value:

        {
          "data": {
            "id": "24",
            "type": "contact-types",
            "attributes": {
              "name": "Approver",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueContactType

        Returns the result of the /contact_types endpoint

    .EXAMPLE
        Get-ITGlueContactType -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /contact_types endpoint

    .EXAMPLE
        Get-ITGlueContactType -AllResults

        Returns every item from the /contact_types endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueContactType -Id 12345

        Returns the result of the /contact_types/{id} endpoint

    .NOTES
        Endpoint : GET /contact_types
        Endpoint : GET /contact_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ContactTypes/Get-ITGlueContactType.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/contact_types/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/contact_types"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\ContactTypes\Get-ITGlueContactType.ps1' 192
#Region '.\Public\ContactTypes\New-ITGlueContactType.ps1' -1

function New-ITGlueContactType {
<#
    .SYNOPSIS
        Create a new contact type

    .DESCRIPTION
        The New-ITGlueContactType cmdlet invokes the POST method of the /contact_types endpoint (Create a new contact type)

        Creates a new contact type in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contact-types",
            "attributes": {
              "name": "Approver"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contact_types
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueContactType -Data @{} -WhatIf

        Shows the POST request to the /contact_types endpoint without sending it

    .NOTES
        Endpoint : POST /contact_types

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ContactTypes/New-ITGlueContactType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/contact_types"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ContactTypes\New-ITGlueContactType.ps1' 95
#Region '.\Public\ContactTypes\Remove-ITGlueContactType.ps1' -1

function Remove-ITGlueContactType {
<#
    .SYNOPSIS
        Delete a contact type

    .DESCRIPTION
        The Remove-ITGlueContactType cmdlet invokes the DELETE method of the /contact_types/{id} endpoint (Delete a contact type)

        Destroys a single contact type by its ID. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueContactType -Id 12345 -WhatIf

        Shows the DELETE request to the /contact_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /contact_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ContactTypes/Remove-ITGlueContactType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/contact_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ContactTypes\Remove-ITGlueContactType.ps1' 73
#Region '.\Public\ContactTypes\Set-ITGlueContactType.ps1' -1

function Set-ITGlueContactType {
<#
    .SYNOPSIS
        Update a contact type

    .DESCRIPTION
        The Set-ITGlueContactType cmdlet invokes the PATCH method of the /contact_types/{id} endpoint (Update a contact type)

        Updates a contact type in your account. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "contact-types",
            "attributes": {
              "name": "No Longer Employed"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - contact_types
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueContactType -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /contact_types/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /contact_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ContactTypes/Set-ITGlueContactType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/contact_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ContactTypes\Set-ITGlueContactType.ps1' 102
#Region '.\Public\Countries\Get-ITGlueCountry.ps1' -1

function Get-ITGlueCountry {
<#
    .SYNOPSIS
        List all countries / Retrieve a country

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueCountry cmdlet invokes the GET method of the /countries endpoint (List all countries)

        Returns a list of supported countries.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "countries",
              "attributes": {
                "name": "Canada",
                "iso": "CA"
              }
            },
            {
              "id": "2",
              "type": "countries",
              "attributes": {
                "name": "United States",
                "iso": "US"
              }
            },
            {
              "id": "3",
              "type": "countries",
              "attributes": {
                "name": "Afghanistan",
                "iso": "AF"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueCountry cmdlet invokes the GET method of the /countries/{id} endpoint (Retrieve a country)

        Returns the details of one of the supported countries.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "countries",
            "attributes": {
              "name": "Canada",
              "iso": "CA"
            }
          }
        }

    .PARAMETER FilterIso
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueCountry

        Returns the result of the /countries endpoint

    .EXAMPLE
        Get-ITGlueCountry -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /countries endpoint

    .EXAMPLE
        Get-ITGlueCountry -AllResults

        Returns every item from the /countries endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueCountry -Id 12345

        Returns the result of the /countries/{id} endpoint

    .NOTES
        Endpoint : GET /countries
        Endpoint : GET /countries/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Countries/Get-ITGlueCountry.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterIso,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/countries/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/countries"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterIso' = 'filter[iso]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Countries\Get-ITGlueCountry.ps1' 194
#Region '.\Public\DocumentFolders\Get-ITGlueDocumentFolder.ps1' -1

function Get-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        List all document folders for a particular organization / Retrieve a document folder for a particular organization

    .DESCRIPTION
        Parameter set [ ByOrganization ] - The Get-ITGlueDocumentFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/document_folders endpoint (List all document folders for a particular organization)

        Returns a list of document folders for a specified organization.

        Filtering by parent_id:

        Omit filter[parent_id]        - returns all document folders
        filter[parent_id]=null        - returns all document folders (no filter applied)
        filter[parent_id]=0           - returns only root-level folders
        filter[parent_id]=<id>        - returns direct child folders of the given parent folder

        Note: Only a single value is accepted; comma-separated values are ignored and return empty results

        Document counts:

        documents-count        - non-archived documents directly in the folder
        total-documents-count  - non-archived documents in the folder and all of its subfolders,
                                 the number shown in the web Documents list.
                                 Only returned when with_total_documents_count=true is passed.

        Both counts include documents in the Recycle Bin, as the web does. Like the web, total-documents-count only adds up the subfolders the requesting user can see, the same folders this endpoint lists: restricted subfolders the user has no access to, and the folders under them, are not counted.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "document-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/documents/folder/1",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [],
                "name": "Parent Folder",
                "parent-id": null,
                "created-at": "2019-07-29T14:36:37.000Z",
                "updated-at": "2019-07-29T14:36:37.000Z",
                "documents-count": 1,
                "total-documents-count": 3
              }
            },
            {
              "id": "2",
              "type": "document-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/documents/folder/2",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [1],
                "name": "Child Folder",
                "parent-id": 1,
                "created-at": "2019-07-30T14:36:37.000Z",
                "updated-at": "2019-07-30T14:36:37.000Z",
                "documents-count": 2,
                "total-documents-count": 2
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueDocumentFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint (Retrieve a document folder for a particular organization)

        Returns the details of an existing document folder. total-documents-count is only returned when with_total_documents_count=true is passed.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "document-folders",
            "attributes": {
              "organization-id": 1,
              "organization-name": "Happy Frog",
              "resource-url": "https://example.com/1/documents/folder/2",
              "restricted": false,
              "my-glue": false,
              "ancestor-ids": [1],
              "name": "Child Folder",
              "parent-id": 1,
              "created-at": "2019-07-30T14:36:37.000Z",
              "updated-at": "2019-07-30T14:36:37.000Z",
              "documents-count": 2,
              "total-documents-count": 2
            }
          }
        },
        "relationships": {
          "documents": {
            "data": [
              {
                "id": "2",
                "type": "documents"
              },
              {
                "id": "3",
                "type": "documents"
              }
            ]
          }
        }

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER WithTotalDocumentsCount
        When true, adds 'total-documents-count' to each folder: non-archived documents in the folder

        and all subfolders the user can see.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

        Allowed values:
        'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/document_folders endpoint

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/document_folders endpoint

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/document_folders endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueDocumentFolder -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint

    .NOTES
        Endpoint : GET /organizations/{organization_id}/relationships/document_folders
        Endpoint : GET /organizations/{organization_id}/relationships/document_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Get-ITGlueDocumentFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByOrganization')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('with_total_documents_count')]
        [bool]$WithTotalDocumentsCount,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'WithTotalDocumentsCount' = 'with_total_documents_count' }
            }
            default {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]'; 'WithTotalDocumentsCount' = 'with_total_documents_count' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DocumentFolders\Get-ITGlueDocumentFolder.ps1' 277
#Region '.\Public\DocumentFolders\New-ITGlueDocumentFolder.ps1' -1

function New-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        Create a document folder for a particular organization

    .DESCRIPTION
        The New-ITGlueDocumentFolder cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/document_folders endpoint (Create a document folder for a particular organization)

        Creates a new document folder under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "document-folders",
            "attributes": {
              "name": "Child Folder",
              "parent-id": 1,
              "restricted": false
            }
          }
        }

        To create multiple document folders, the JSON object will look something like:

        {
          "data": [
            {
              "type": "document-folders",
              "attributes": {...}
            },
            {
              "type": "document-folders",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueDocumentFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/document_folders endpoint without sending it

    .NOTES
        Endpoint : POST /organizations/{organization_id}/relationships/document_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/New-ITGlueDocumentFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentFolders\New-ITGlueDocumentFolder.ps1' 115
#Region '.\Public\DocumentFolders\Remove-ITGlueDocumentFolder.ps1' -1

function Remove-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        Delete multiple document folders for a particular organization

    .DESCRIPTION
        The Remove-ITGlueDocumentFolder cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/document_folders endpoint (Delete multiple document folders for a particular organization)

        Deletes one or more specified document folders. Returns the deleted document folders and a 200 status code if successful. Returns 422 Unprocessable Entity error if trying to delete a document folder that has dependent folders or documents.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "document-folders",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "document-folders",
              "attributes": {
                "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document_folders
        - attributes (object):
          - id (integer)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER Id
        The IDs of the document folders to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocumentFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/document_folders endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations/{organization_id}/relationships/document_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Remove-ITGlueDocumentFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false)]
        [int64[]]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        elseif ($PSBoundParameters.ContainsKey('Id')) {
            $HasData = $true
            $RequestData = @(foreach ($Item in $Id) { @{ type = 'document-folders'; attributes = @{ 'id' = $Item } } })
        }
        else { throw "[ $FunctionName ] - Define -Data or -Id" }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentFolders\Remove-ITGlueDocumentFolder.ps1' 136
#Region '.\Public\DocumentFolders\Set-ITGlueDocumentFolder.ps1' -1

function Set-ITGlueDocumentFolder {
<#
    .SYNOPSIS
        Update multiple document folders / Update a document folder for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueDocumentFolder cmdlet invokes the PATCH method of the /document_folders endpoint (Update multiple document folders)

        Updates a list of document folders, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "document-folders",
              "attributes": {
                "id": 1,
                "name": "Parent Folder"
              }
            },
            {
              "type": "document-folders",
              "attributes": {
                "id": 2,
                "name": "Child Folder"
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueDocumentFolder cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/document_folders/{id} endpoint (Update a document folder for a particular organization)

        Updates the details of an existing document folder.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "document-folders",
            "attributes": {
              "name": "Folder Name"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document_folders
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - my_glue (boolean)
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - parent_id (integer)
          - restricted (boolean)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER NewName
        The new name of the document folder

        Sets the name attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueDocumentFolder -Data @{} -WhatIf

        Shows the PATCH request to the /document_folders endpoint without sending it

    .EXAMPLE
        Set-ITGlueDocumentFolder -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/document_folders/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /document_folders
        Endpoint : PATCH /organizations/{organization_id}/relationships/document_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentFolders/Set-ITGlueDocumentFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [string]$NewName,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/document_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data', 'NewName'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                else {
                    $Attributes = @{}
                    if ($PSBoundParameters.ContainsKey('NewName')) { $Attributes['name'] = $NewName }
                    if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -NewName" }
                    $HasData = $true
                    $RequestData = @{ type = 'document-folders'; attributes = $Attributes }
                }
            }
            default {
                $ResourceUri = "/document_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentFolders\Set-ITGlueDocumentFolder.ps1' 188
#Region '.\Public\DocumentImages\Get-ITGlueDocumentImage.ps1' -1

function Get-ITGlueDocumentImage {
<#
    .SYNOPSIS
        Retrieve a specific document image

    .DESCRIPTION
        The Get-ITGlueDocumentImage cmdlet invokes the GET method of the /document_images/{id} endpoint (Retrieve a specific document image)

        Returns details of a specific document image including URLs for all size variants.

        Example return value (Gallery image):

        {
          "data": {
            "id": "15",
            "type": "document-images",
            "attributes": {
              "name": "screenshot.png",
              "size": 245678,
              "document-id": 42,
              "document-gallery-id": 12,
              "target": {
                "type": "gallery",
                "id": 12
              },
              "original-src": "https://storage.example.com/developer/images/15/original/screenshot.png",
              "slim-src": "https://storage.example.com/developer/images/15/slim/screenshot.png",
              "thumbnail-src": "https://storage.example.com/developer/images/15/thumbnail/screenshot.png",
              "inline-resource-url": null,
              "created-at": "2024-01-10T14:00:00.000Z",
              "updated-at": "2024-01-10T14:00:00.000Z"
            }
          }
        }

        Example return value (Inline image):

        {
          "data": {
            "id": "16",
            "type": "document-images",
            "attributes": {
              "name": "diagram.png",
              "size": 189234,
              "document-id": 42,
              "document-gallery-id": null,
              "target": {
                "type": "document",
                "id": 42
              },
              "original-src": "https://storage.example.com/developer/images/16/original/diagram.png",
              "slim-src": "https://storage.example.com/developer/images/16/slim/diagram.png",
              "thumbnail-src": "https://storage.example.com/developer/images/16/thumbnail/diagram.png",
              "inline-resource-url": "/1065811/docs/2288222/developer/images/16",
              "created-at": "2024-01-10T15:00:00.000Z",
              "updated-at": "2024-01-10T15:00:00.000Z"
            }
          }
        }

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocumentImage -Id 12345

        Returns the result of the /document_images/{id} endpoint

    .NOTES
        Endpoint : GET /document_images/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentImages/Get-ITGlueDocumentImage.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/document_images/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DocumentImages\Get-ITGlueDocumentImage.ps1' 119
#Region '.\Public\DocumentImages\New-ITGlueDocumentImage.ps1' -1

function New-ITGlueDocumentImage {
<#
    .SYNOPSIS
        Create a new document image

    .DESCRIPTION
        The New-ITGlueDocumentImage cmdlet invokes the POST method of the /document_images endpoint (Create a new document image)

        Creates a new document image. Images are placed using the 'target' attribute which specifies whether the image is for a gallery or inline in a document.

        The image must be uploaded as Base64-encoded content with a file name.

        Required attributes:

        - target: { type: 'gallery'|'document', id: integer }
        - image.content: Base64-encoded image data
        - image.file-name: Original filename with extension

        Example request (Gallery image):

        {
          "data": {
            "type": "document-images",
            "attributes": {
              "target": {
                "type": "gallery",
                "id": 12
              },
              "image": {
                "content": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
                "file-name": "test-image.png"
              }
            }
          }
        }

        Example request (Inline image):

        {
          "data": {
            "type": "document-images",
            "attributes": {
              "target": {
                "type": "document",
                "id": 42
              },
              "image": {
                "content": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==",
                "file-name": "inline-diagram.png"
              }
            }
          }
        }

        The response includes URLs for all generated image variants and the target attribute:

        {
          "data": {
            "id": "17",
            "type": "document-images",
            "attributes": {
              "name": "test-image.png",
              "size": 12345,
              "document-id": 42,
              "document-gallery-id": 12,
              "target": {
                "type": "gallery",
                "id": 12
              },
              "original-src": "https://storage.example.com/developer/images/17/original/test-image.png",
              "slim-src": "https://storage.example.com/developer/images/17/slim/test-image.png",
              "thumbnail-src": "https://storage.example.com/developer/images/17/thumbnail/test-image.png",
              "inline-resource-url": null,
              "created-at": "2024-01-10T16:00:00.000Z",
              "updated-at": "2024-01-10T16:00:00.000Z"
            }
          }
        }

        Example response (Inline image for use in section content):

        {
          "data": {
            "id": "18",
            "type": "document-images",
            "attributes": {
              "name": "inline-test.png",
              "size": 54321,
              "document-id": 42,
              "document-gallery-id": null,
              "target": {
                "type": "document",
                "id": 42
              },
              "original-src": "https://storage.example.com/developer/images/18/original/inline-test.png",
              "slim-src": "https://storage.example.com/developer/images/18/slim/inline-test.png",
              "thumbnail-src": "https://storage.example.com/developer/images/18/thumbnail/inline-test.png",
              "inline-resource-url": "/1065811/docs/2288222/developer/images/18",
              "created-at": "2024-01-10T17:00:00.000Z",
              "updated-at": "2024-01-10T17:00:00.000Z"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document-images
        - attributes (object):
          - id (integer) - Required identifier for updates
          - image (object) - Image data with content and file_name
          - target (object) - Polymorphic target specifying image placement - { type: 'gallery'|'document', id: integer }

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueDocumentImage -Data @{} -WhatIf

        Shows the POST request to the /document_images endpoint without sending it

    .NOTES
        Endpoint : POST /document_images

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentImages/New-ITGlueDocumentImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/document_images"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentImages\New-ITGlueDocumentImage.ps1' 180
#Region '.\Public\DocumentImages\Remove-ITGlueDocumentImage.ps1' -1

function Remove-ITGlueDocumentImage {
<#
    .SYNOPSIS
        Delete a document image

    .DESCRIPTION
        The Remove-ITGlueDocumentImage cmdlet invokes the DELETE method of the /document_images/{id} endpoint (Delete a document image)

        Deletes the specified document image and all its size variants.

        Note: Deleting an image that is referenced in document content (as an inline image) will not automatically remove the <img> tags from the content. The inline image validation will remove broken image references on the next content save.

        Returns 204 No Content on successful deletion.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocumentImage -Id 12345 -WhatIf

        Shows the DELETE request to the /document_images/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /document_images/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentImages/Remove-ITGlueDocumentImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/document_images/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentImages\Remove-ITGlueDocumentImage.ps1' 77
#Region '.\Public\Documents\Get-ITGlueDocument.ps1' -1

function Get-ITGlueDocument {
<#
    .SYNOPSIS
        List all documents for a particular organization / Retrieve complete information of a document including its sections / Retrieve complete information of a document including its sections in the specified organization

    .DESCRIPTION
        Parameter set [ ByOrganization ] - The Get-ITGlueDocument cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/documents endpoint (List all documents for a particular organization)

        Returns a list of documents for a specified organization.

        Sub-documents (documents created inside another document) have no folder of their own: they belong to the folder of their parent. Each document has a document-id attribute: null for a top-level document, or the id of the parent document for a sub-document.

        Sub-documents in the list:

        Root list (filter[document_folder_id] omitted or 0)  - top-level documents only
        filter[document_folder_id]=<id> (or a list of ids)   - documents in the folder(s) and their sub-documents
        filter[document_folder_id]=null                      - all documents, sub-documents included

        Filtering by document_id:

        Omit filter[document_id]       - the defaults above
        filter[document_id]=null       - top-level documents only (also 0); excludes sub-documents in folders too
        filter[document_id]=<id>       - only the sub-documents of that document. filter[document_folder_id]
                                         is ignored, because sub-documents have no folder of their own.

        Filtering by document_folder_id:

        Omit filter[document_folder_id]        - returns only root-level documents
        filter[document_folder_id]=null        - returns all documents (no filter applied)
        filter[document_folder_id]=0           - returns only root-level documents
        filter[document_folder_id]=<id>        - returns documents inside the specified folder
        filter[document_folder_id]=1,2,3       - returns documents in folders 1, 2, or 3
        filter[document_folder_id]=0,1,2       - returns root-level documents plus documents in folders 1 and 2
        filter[document_folder_id]=null,1,2    - returns documents in folders 1 and 2 (null tokens are stripped in comma-separated context)

        Note: Omitting the filter and passing [filter](document_folder_id)=null have different effects (root-level only vs. all documents). This asymmetry is intentional and kept for backward compatibility with the previous API default behavior.

        Filtering by archived:

        Omit filter[archived]        - returns archived and non-archived documents
        filter[archived]=false       - returns only non-archived documents
        filter[archived]=true        - returns only archived documents

        Can be combined with [filter](document_folder_id).

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "documents",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Test Organization",
                "resource-url": "http://test-msp.itglue.localhost:8080/2/docs/1",
                "restricted": true,
                "my-glue": false,
                "name": "Forbidden Fly",
                "created-at": "2023-07-17T16:38:21.000Z",
                "updated-at": "2023-08-01T19:53:37.000Z",
                "public": false,
                "document-folder-id": null,
                "document-id": null,
                "is-uploaded": false,
                "user-id": 1,
                "published-by": 1,
                "published-at": "2023-08-01T19:53:37.000Z",
                "archived": false,
                "content": "--- serialized document content ---",
                "support-office-online": false,
                "office-online-resource-url": "http://test-msp.itglue.localhost:8080/2/docs/1"
              },
              "relationships": {}
            },
            {
              "id": "4",
              "type": "documents",
              "attributes": {
                  "organization-id": 2,
                  "organization-name": "Test Organization",
                  "resource-url": "http://test-msp.itglue.localhost:8080/2/docs/4",
                  "restricted": false,
                  "my-glue": false,
                  "name": "Asldkfml",
                  "created-at": "2023-07-27T21:36:58.000Z",
                  "updated-at": "2023-07-27T21:37:43.000Z",
                  "public": false,
                  "document-folder-id": null,
                  "document-id": null,
                  "is-uploaded": false,
                  "user-id": 1,
                  "published-by": 1,
                  "published-at": "2023-07-27T21:37:43.000Z",
                  "archived": false,
                  "content": "--- serialized document content ---",
                  "support-office-online": false,
                  "office-online-resource-url": "http://test-msp.itglue.localhost:8080/2/docs/4"
              },
              "relationships": {}
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueDocument cmdlet invokes the GET method of the /documents/{id} endpoint (Retrieve complete information of a document including its sections)

        Endpoint to retrieve complete document information including all sections and embedded content.

        The response includes a "sections" attribute containing an array of all document sections (Document::Text, Document::Heading, Document::Gallery, Document::Step) in sort order.

        For Text and Step sections, two content attributes are provided:

        - "content": Raw HTML as stored (with relative image paths like /org_id/docs/doc_id/developer/images/img_id)
        - "rendered-content": Processed HTML with S3 URLs for inline images (use for display purposes)

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Gislason LLC",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Gluten-free single-origin coffee mustache lo-fi before they sold out.",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "published-by": 1,
              "published-at": "2021-01-28T23:50:22.000Z",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8",
              "sections": [
                {
                  "id": "1",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Heading",
                    "resource-id": 10,
                    "level": 1,
                    "content": "Introduction",
                    "sort": 0,
                    "created-at": "2024-01-10T10:00:00.000Z",
                    "updated-at": "2024-01-10T10:00:00.000Z"
                  }
                },
                {
                  "id": "2",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Text",
                    "resource-id": 15,
                    "content": "
        This is text with <img src="/8/docs/8/developer/images/100">
        ",
                    "rendered-content": "
        This is text with <img src="https://s3.region.amazonaws.com/bucket/developer/images/000/000/100/original/image.png">
        ",
                    "sort": 1,
                    "created-at": "2024-01-10T10:05:00.000Z",
                    "updated-at": "2024-01-10T10:05:00.000Z"
                  }
                },
                {
                  "id": "3",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Step",
                    "resource-id": 20,
                    "content": "
        Step 1 instructions
        ",
                    "rendered-content": "
        Step 1 instructions
        ",
                    "duration": 600,
                    "reset-count": false,
                    "document-gallery-id": 5,
                    "sort": 2,
                    "created-at": "2024-01-10T10:10:00.000Z",
                    "updated-at": "2024-01-10T10:10:00.000Z",
                    "document-images": [
                      {
                        "id": "8",
                        "type": "document-images",
                        "attributes": {
                          "name": "step-image.png",
                          "size": 24576,
                          "created-at": "2024-01-10T10:05:00.000Z",
                          "updated-at": "2024-01-10T10:05:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 5,
                          "target": { "type": "gallery", "id": 5 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/8/original/step-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/8/slim/step-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/8/thumbnail/step-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                },
                {
                  "id": "4",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Gallery",
                    "resource-id": 25,
                    "document-gallery-id": 10,
                    "sort": 3,
                    "created-at": "2024-01-10T10:15:00.000Z",
                    "updated-at": "2024-01-10T10:15:00.000Z",
                    "document-images": [
                      {
                        "id": "9",
                        "type": "document-images",
                        "attributes": {
                          "name": "gallery-image.png",
                          "size": 34567,
                          "created-at": "2024-01-10T10:12:00.000Z",
                          "updated-at": "2024-01-10T10:12:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 10,
                          "target": { "type": "gallery", "id": 10 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/9/original/gallery-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/9/slim/gallery-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/9/thumbnail/gallery-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueDocument cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/documents/{id} endpoint (Retrieve complete information of a document including its sections in the specified organization)

        Endpoint to retrieve complete document information including all sections and embedded content.

        The response includes a "sections" attribute containing an array of all document sections (Document::Text, Document::Heading, Document::Gallery, Document::Step) in sort order.

        For Text and Step sections, two content attributes are provided:

        - "content": Raw HTML as stored (with relative image paths like /org_id/docs/doc_id/developer/images/img_id)
        - "rendered-content": Processed HTML with S3 URLs for inline images (use for display purposes)

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Gislason LLC",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Gluten-free single-origin coffee mustache lo-fi before they sold out.",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "published-by": 1,
              "published-at": "2021-01-28T23:50:22.000Z",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8",
              "sections": [
                {
                  "id": "1",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Heading",
                    "resource-id": 10,
                    "level": 1,
                    "content": "Introduction",
                    "sort": 0,
                    "created-at": "2024-01-10T10:00:00.000Z",
                    "updated-at": "2024-01-10T10:00:00.000Z"
                  }
                },
                {
                  "id": "2",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Text",
                    "resource-id": 15,
                    "content": "
        This is text with <img src="/8/docs/8/developer/images/100">
        ",
                    "rendered-content": "
        This is text with <img src="https://s3.region.amazonaws.com/bucket/developer/images/000/000/100/original/image.png">
        ",
                    "sort": 1,
                    "created-at": "2024-01-10T10:05:00.000Z",
                    "updated-at": "2024-01-10T10:05:00.000Z"
                  }
                },
                {
                  "id": "3",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Step",
                    "resource-id": 20,
                    "content": "
        Step 1 instructions
        ",
                    "rendered-content": "
        Step 1 instructions
        ",
                    "duration": 600,
                    "reset-count": false,
                    "document-gallery-id": 5,
                    "sort": 2,
                    "created-at": "2024-01-10T10:10:00.000Z",
                    "updated-at": "2024-01-10T10:10:00.000Z",
                    "document-images": [
                      {
                        "id": "8",
                        "type": "document-images",
                        "attributes": {
                          "name": "step-image.png",
                          "size": 24576,
                          "created-at": "2024-01-10T10:05:00.000Z",
                          "updated-at": "2024-01-10T10:05:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 5,
                          "target": { "type": "gallery", "id": 5 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/8/original/step-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/8/slim/step-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/8/thumbnail/step-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                },
                {
                  "id": "4",
                  "type": "document-sections",
                  "attributes": {
                    "resource-type": "Document::Gallery",
                    "resource-id": 25,
                    "document-gallery-id": 10,
                    "sort": 3,
                    "created-at": "2024-01-10T10:15:00.000Z",
                    "updated-at": "2024-01-10T10:15:00.000Z",
                    "document-images": [
                      {
                        "id": "9",
                        "type": "document-images",
                        "attributes": {
                          "name": "gallery-image.png",
                          "size": 34567,
                          "created-at": "2024-01-10T10:12:00.000Z",
                          "updated-at": "2024-01-10T10:12:00.000Z",
                          "document-id": 8,
                          "document-gallery-id": 10,
                          "target": { "type": "gallery", "id": 10 },
                          "original-src": "https://s3.amazonaws.com/bucket/developer/images/9/original/gallery-image.png",
                          "slim-src": "https://s3.amazonaws.com/bucket/developer/images/9/slim/gallery-image.png",
                          "thumbnail-src": "https://s3.amazonaws.com/bucket/developer/images/9/thumbnail/gallery-image.png",
                          "inline-resource-url": null
                        }
                      }
                    ]
                  }
                }
              ]
            }
          }
        }

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterDocumentFolderId
        Notes: Comma separated values

    .PARAMETER FilterDocumentId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'attachments', 'related_items'

        Allowed values:
        'attachments', 'related_items'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/documents endpoint

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/documents endpoint

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/documents endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueDocument -Id 12345

        Returns the result of the /documents/{id} endpoint

    .EXAMPLE
        Get-ITGlueDocument -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/documents/{id} endpoint

    .NOTES
        Endpoint : GET /organizations/{organization_id}/relationships/documents
        Endpoint : GET /documents/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/documents/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Get-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByOrganization')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterDocumentFolderId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterDocumentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('attachments', 'related_items')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterDocumentFolderId' = 'filter[document_folder_id]'; 'FilterDocumentId' = 'filter[document_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Documents\Get-ITGlueDocument.ps1' 561
#Region '.\Public\Documents\New-ITGlueDocument.ps1' -1

function New-ITGlueDocument {
<#
    .SYNOPSIS
        Create a document / Create a document for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueDocument cmdlet invokes the POST method of the /documents endpoint (Create a document)

        Creates a new document under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object. Attachments are optional and can be omitted.

        Example with attachments (line breaks in values are added for readability):

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "test_document_name",
              "public": true,
              "is_uploaded": "true",
              "document_folder_id": 45
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "type": "attachments",
                    "attributes": {
                      "attachment": {
                        "content": "SGVsbG8sIHdvcmxkIQ==",
                        "file_name": "HellowWorld.txt"
                      }
                    }
                  }
                ]
              }
            }
          }
        }

        Example without attachments:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "Simple Document",
              "public": false,
              "is_uploaded": "true",
              "document_folder_id": 45
            }
          }
        }

        To create multiple documents, the JSON object will look something like:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "documents",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueDocument cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/documents endpoint (Create a document for a particular organization)

        Creates a new document under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object. Attachments are optional and can be omitted.

        Example with attachments (line breaks in values are added for readability):

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "test_document_name",
              "public": true,
              "is_uploaded": "true",
              "document_folder_id": 45
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "type": "attachments",
                    "attributes": {
                      "attachment": {
                        "content": "SGVsbG8sIHdvcmxkIQ==",
                        "file_name": "HellowWorld.txt"
                      }
                    }
                  }
                ]
              }
            }
          }
        }

        Example without attachments:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "organization_id": 2,
              "name": "Simple Document",
              "public": false,
              "is_uploaded": "true",
              "document_folder_id": 45
            }
          }
        }

        To create multiple documents, the JSON object will look something like:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {...},
              "relationships": {...}
            },
            {
              "type": "documents",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueDocument -Data @{} -WhatIf

        Shows the POST request to the /documents endpoint without sending it

    .EXAMPLE
        New-ITGlueDocument -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/documents endpoint without sending it

    .NOTES
        Endpoint : POST /documents
        Endpoint : POST /organizations/{organization_id}/relationships/documents

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/New-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Documents\New-ITGlueDocument.ps1' 235
#Region '.\Public\Documents\Publish-ITGlueDocument.ps1' -1

function Publish-ITGlueDocument {
<#
    .SYNOPSIS
        Publish a document / Publish a document in the specified organization

    .DESCRIPTION
        Parameter set [ ById ] - The Publish-ITGlueDocument cmdlet invokes the PATCH method of the /documents/{id}/publish endpoint (Publish a document)

        Publishes a document by setting the published_at timestamp, the publisher information, and serializing the document's content.

        When published by a user, sets:

        - published_at: current timestamp
        - published_by: user ID
        - updated_by: user ID

        When published via API key, sets:

        - published_at: current timestamp
        - api_key_published_by: API key ID
        - api_key_updated_by: API key ID

        Returns the published document if successful.

        This endpoint does not require a request body.

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Example Organization",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Example Document",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "published-by": 1,
              "published-at": "2026-01-23T12:00:00.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "content": "---\n- id: 109\n  document_id: 8\n  ancestry: \n  resource_id: 39\n  resource_type: Document::Heading\n  sort: 0",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Publish-ITGlueDocument cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/documents/{id}/publish endpoint (Publish a document in the specified organization)

        Publishes a document by setting the published_at timestamp, the publisher information, and serializing the document's content.

        When published by a user, sets:

        - published_at: current timestamp
        - published_by: user ID
        - updated_by: user ID

        When published via API key, sets:

        - published_at: current timestamp
        - api_key_published_by: API key ID
        - api_key_updated_by: API key ID

        Returns the published document if successful.

        This endpoint does not require a request body.

        Example return value:

        {
          "data": {
            "id": "8",
            "type": "documents",
            "attributes": {
              "organization-id": 8,
              "organization-name": "Example Organization",
              "resource-url": "http://tenant1.itglue.com/8/docs/8",
              "restricted": false,
              "my-glue": false,
              "name": "Example Document",
              "created-at": "2021-01-28T23:50:22.000Z",
              "updated-at": "2021-01-28T23:50:22.000Z",
              "published-by": 1,
              "published-at": "2026-01-23T12:00:00.000Z",
              "public": false,
              "document-folder-id": null,
              "document-id": null,
              "is-uploaded": false,
              "user-id": 1,
              "content": "---\n- id: 109\n  document_id: 8\n  ancestry: \n  resource_id: 39\n  resource_type: Document::Heading\n  sort: 0",
              "support-office-online": false,
              "office-online-resource-url": "http://tenant1.itglue.com/8/docs/8"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Publish-ITGlueDocument -Id 12345 -WhatIf

        Shows the PATCH request to the /documents/{id}/publish endpoint without sending it

    .EXAMPLE
        Publish-ITGlueDocument -OrganizationId 12345 -Id 12345 -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/documents/{id}/publish endpoint without sending it

    .NOTES
        Endpoint : PATCH /documents/{id}/publish
        Endpoint : PATCH /organizations/{organization_id}/relationships/documents/{id}/publish

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Publish-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents/$([System.Uri]::EscapeDataString($Id))/publish"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($Id))/publish"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Documents\Publish-ITGlueDocument.ps1' 192
#Region '.\Public\Documents\Remove-ITGlueDocument.ps1' -1

function Remove-ITGlueDocument {
<#
    .SYNOPSIS
        Delete multiple documents / Delete multiple documents for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueDocument cmdlet invokes the DELETE method of the /documents endpoint (Delete multiple documents)

        Deletes one or more specified documents. Returns the deleted documents and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "documents",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Remove-ITGlueDocument cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/documents endpoint (Delete multiple documents for a particular organization)

        Deletes one or more specified documents. Returns the deleted documents and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "documents",
              "attributes": {
                "id": 10
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - documents
        - attributes (object):
          - archived (boolean)
          - document_folder_id (integer) - Not permitted in PUT/PATCH, optional in POST
          - id (integer) - Required identifier for bulk updates
          - is_uploaded (boolean) - Not permitted in PUT/PATCH, optional in POST
          - my_glue (boolean)
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - public (boolean)
          - restricted (boolean)

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        The IDs of the documents to delete

        Sets the id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocument -Data @{} -WhatIf

        Shows the DELETE request to the /documents endpoint without sending it

    .EXAMPLE
        Remove-ITGlueDocument -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/documents endpoint without sending it

    .NOTES
        Endpoint : DELETE /documents
        Endpoint : DELETE /organizations/{organization_id}/relationships/documents

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Remove-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64[]]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'documents'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
            default {
                $ResourceUri = "/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'Id'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
                elseif ($PSBoundParameters.ContainsKey('Id')) {
                    $HasData = $true
                    $RequestData = @(foreach ($Item in $Id) { @{ type = 'documents'; attributes = @{ 'id' = $Item } } })
                }
                else { throw "[ $FunctionName ] - Define -Data or -Id" }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Documents\Remove-ITGlueDocument.ps1' 179
#Region '.\Public\Documents\Set-ITGlueDocument.ps1' -1

function Set-ITGlueDocument {
<#
    .SYNOPSIS
        Update multiple documents / Update a document / Update a document for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /documents endpoint (Update multiple documents)

        Updates a list of items, also known as bulk updating.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        Bulk updates using a nested relationships route are not supported.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "documents",
              "attributes": {
                "id": "10",
                "name": "New Document Name 1",
                "archived": true,
                "public": false
              }
            },
            {
              "type": "documents",
              "attributes": {
                "id": "11",
                "name": "New Document Name 2",
                "archived": true,
                "public": false
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /documents/{id} endpoint (Update a document)

        Updates an existing document. Returns the updated object if successful.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "name": "Document Name",
              "archived": true,
              "restricted": false,
              "public": false
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueDocument cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/documents/{id} endpoint (Update a document for a particular organization)

        Updates an existing document. Returns the updated object if successful.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "documents",
            "attributes": {
              "name": "Document Name",
              "archived": true,
              "restricted": false,
              "public": false
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - documents
        - attributes (object):
          - archived (boolean)
          - document_folder_id (integer) - Not permitted in PUT/PATCH, optional in POST
          - id (integer) - Required identifier for bulk updates
          - is_uploaded (boolean) - Not permitted in PUT/PATCH, optional in POST
          - my_glue (boolean)
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - public (boolean)
          - restricted (boolean)

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueDocument -Data @{} -WhatIf

        Shows the PATCH request to the /documents endpoint without sending it

    .EXAMPLE
        Set-ITGlueDocument -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /documents/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueDocument -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/documents/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /documents
        Endpoint : PATCH /documents/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/documents/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Documents/Set-ITGlueDocument.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/documents/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/documents"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Documents\Set-ITGlueDocument.ps1' 207
#Region '.\Public\DocumentSections\Get-ITGlueDocumentSection.ps1' -1

function Get-ITGlueDocumentSection {
<#
    .SYNOPSIS
        List all sections for a document / Retrieve a specific section

    .DESCRIPTION
        Parameter set [ ByDocument ] - The Get-ITGlueDocumentSection cmdlet invokes the GET method of the /documents/{document_id}/relationships/sections endpoint (List all sections for a document)

        Returns a list of sections for the specified document, ordered by sort. Sections are polymorphic and contain different attributes based on resource_type.

        For Text and Step sections, two content attributes are provided:

        - "content": The raw HTML as stored (with relative image paths)
        - "rendered-content": Processed HTML with S3 URLs for inline images (use for display)

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "document-sections",
              "attributes": {
                "resource-type": "Document::Heading",
                "resource-id": 10,
                "level": 1,
                "content": "Introduction",
                "sort": 0,
                "created-at": "2024-01-10T10:00:00.000Z",
                "updated-at": "2024-01-10T10:00:00.000Z"
              }
            },
            {
              "id": "2",
              "type": "document-sections",
              "attributes": {
                "resource-type": "Document::Text",
                "resource-id": 15,
                "content": "
        This is <img src="/1065811/docs/2288222/developer/images/794078">
        ",
                "rendered-content": "
        This is <img src="https://s3.region.amazonaws.com/bucket/document/developer/images/000/794/078/original/image.png">
        ",
                "sort": 1,
                "created-at": "2024-01-10T10:05:00.000Z",
                "updated-at": "2024-01-10T10:05:00.000Z"
              }
            },
            {
              "id": "3",
              "type": "document-sections",
              "attributes": {
                "resource-type": "Document::Step",
                "resource-id": 20,
                "content": "
        Step 1: <img src="/1065811/docs/2288222/developer/images/794079">
        ",
                "rendered-content": "
        Step 1: <img src="https://s3.region.amazonaws.com/bucket/document/developer/images/000/794/079/original/image.png">
        ",
                "duration": 5,
                "reset-count": false,
                "document-gallery-id": 5,
                "sort": 2,
                "created-at": "2024-01-10T10:10:00.000Z",
                "updated-at": "2024-01-10T10:10:00.000Z",
                "document-images": [
                  {
                    "id": "8",
                    "type": "document-images",
                    "attributes": {
                      "name": "step-image.png",
                      "size": 24576,
                      "created-at": "2024-01-10T10:05:00.000Z",
                      "updated-at": "2024-01-10T10:05:00.000Z",
                      "document-id": 20,
                      "document-gallery-id": 5,
                      "target": { "type": "gallery", "id": 5 },
                      "original-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/008/original/step-image.png",
                      "slim-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/008/slim/step-image.png",
                      "thumbnail-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/008/thumbnail/step-image.png",
                      "inline-resource-url": null
                    }
                  }
                ]
              }
            },
            {
              "id": "4",
              "type": "document-sections",
              "attributes": {
                "resource-type": "Document::Gallery",
                "resource-id": 25,
                "document-gallery-id": 6,
                "sort": 3,
                "created-at": "2024-01-10T10:15:00.000Z",
                "updated-at": "2024-01-10T10:15:00.000Z",
                "document-images": [
                  {
                    "id": "9",
                    "type": "document-images",
                    "attributes": {
                      "name": "gallery-image-1.jpg",
                      "size": 102400,
                      "created-at": "2024-01-10T10:12:00.000Z",
                      "updated-at": "2024-01-10T10:12:00.000Z",
                      "document-id": null,
                      "document-gallery-id": 6,
                      "target": { "type": "gallery", "id": 6 },
                      "original-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/009/original/gallery-image-1.jpg",
                      "slim-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/009/slim/gallery-image-1.jpg",
                      "thumbnail-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/009/thumbnail/gallery-image-1.jpg",
                      "inline-resource-url": null
                    }
                  },
                  {
                    "id": "10",
                    "type": "document-images",
                    "attributes": {
                      "name": "gallery-image-2.jpg",
                      "size": 98304,
                      "created-at": "2024-01-10T10:13:00.000Z",
                      "updated-at": "2024-01-10T10:13:00.000Z",
                      "document-id": null,
                      "document-gallery-id": 6,
                      "target": { "type": "gallery", "id": 6 },
                      "original-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/010/original/gallery-image-2.jpg",
                      "slim-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/010/slim/gallery-image-2.jpg",
                      "thumbnail-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/010/thumbnail/gallery-image-2.jpg",
                      "inline-resource-url": null
                    }
                  }
                ]
              }
            }
          ]
        }

        Parameter set [ ByDocumentById ] - The Get-ITGlueDocumentSection cmdlet invokes the GET method of the /documents/{document_id}/relationships/sections/{id} endpoint (Retrieve a specific section)

        Returns details of a specific document section. The attributes returned depend on the resource_type.

        For Text and Step sections, two content attributes are provided:

        - "content": The raw HTML as stored (with relative image paths - use for editing)
        - "rendered-content": Processed HTML with S3 URLs for inline images (use for display)

        Example return value (Text section with inline image):

        {
          "data": {
            "id": "5",
            "type": "document-sections",
            "attributes": {
              "resource-type": "Document::Text",
              "resource-id": 30,
              "content": "
        Detailed explanation <img src="/1065811/docs/2288222/developer/images/794078">
        ",
              "rendered-content": "
        Detailed explanation <img src="https://s3.region.amazonaws.com/bucket/document/developer/images/000/794/078/original/image.png">
        ",
              "sort": 2,
              "created-at": "2024-01-10T11:00:00.000Z",
              "updated-at": "2024-01-10T11:30:00.000Z"
            }
          }
        }

        Example return value (Step section with images):

        {
          "data": {
            "id": "6",
            "type": "document-sections",
            "attributes": {
              "resource-type": "Document::Step",
              "resource-id": 35,
              "content": "
        Follow these steps carefully.
        ",
              "rendered-content": "
        Follow these steps carefully.
        ",
              "duration": 5,
              "reset-count": true,
              "document-gallery-id": 12,
              "sort": 4,
              "created-at": "2024-01-10T12:00:00.000Z",
              "updated-at": "2024-01-10T12:30:00.000Z",
              "document-images": [
                {
                  "id": "20",
                  "type": "document-images",
                  "attributes": {
                    "name": "procedure-image.png",
                    "size": 51200,
                    "created-at": "2024-01-10T12:01:00.000Z",
                    "updated-at": "2024-01-10T12:01:00.000Z",
                    "document-id": null,
                    "document-gallery-id": 12,
                    "target": { "type": "gallery", "id": 12 },
                    "original-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/020/original/procedure-image.png",
                    "slim-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/020/slim/procedure-image.png",
                    "thumbnail-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/020/thumbnail/procedure-image.png",
                    "inline-resource-url": null
                  }
                },
                {
                  "id": "21",
                  "type": "document-images",
                  "attributes": {
                    "name": "procedure-image-2.png",
                    "size": 48000,
                    "created-at": "2024-01-10T12:02:00.000Z",
                    "updated-at": "2024-01-10T12:02:00.000Z",
                    "document-id": null,
                    "document-gallery-id": 12,
                    "target": { "type": "gallery", "id": 12 },
                    "original-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/021/original/procedure-image-2.png",
                    "slim-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/021/slim/procedure-image-2.png",
                    "thumbnail-src": "https://s3.region.amazonaws.com/bucket/document/developer/images/000/000/021/thumbnail/procedure-image-2.png",
                    "inline-resource-url": null
                  }
                }
              ]
            }
          }
        }

    .PARAMETER DocumentId
        Required for nested relationships route

    .PARAMETER FilterDocumentId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterResourceType
        Notes: Comma separated values

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'sort', 'id', 'created_at', 'updated_at'

        Allowed values:
        'sort', '-sort', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDocumentSection -DocumentId 12345

        Returns the result of the /documents/{document_id}/relationships/sections endpoint

    .EXAMPLE
        Get-ITGlueDocumentSection -DocumentId 12345 -Id 12345

        Returns the result of the /documents/{document_id}/relationships/sections/{id} endpoint

    .NOTES
        Endpoint : GET /documents/{document_id}/relationships/sections
        Endpoint : GET /documents/{document_id}/relationships/sections/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentSections/Get-ITGlueDocumentSection.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByDocument')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByDocument')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByDocumentById')]
        [Alias('document_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DocumentId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByDocumentById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByDocument')]
        [int64]$FilterDocumentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByDocument')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByDocument')]
        [string]$FilterResourceType,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByDocument')]
        [ValidateSet('sort', '-sort', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByDocumentById' {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId', 'Id'
            }
            default {
                $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId' -NameMap @{ 'FilterDocumentId' = 'filter[document_id]'; 'FilterId' = 'filter[id]'; 'FilterResourceType' = 'filter[resource_type]' }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DocumentSections\Get-ITGlueDocumentSection.ps1' 343
#Region '.\Public\DocumentSections\New-ITGlueDocumentSection.ps1' -1

function New-ITGlueDocumentSection {
<#
    .SYNOPSIS
        Create a new section

    .DESCRIPTION
        The New-ITGlueDocumentSection cmdlet invokes the POST method of the /documents/{document_id}/relationships/sections endpoint (Create a new section)

        Creates a new section in the specified document. The resource_type attribute determines which type of section is created and which additional attributes are required.

        Resource Types and their specific attributes:

        - Document::Text: content
        - Document::Heading: content, level (1-6)
        - Document::Gallery: (no additional attributes)
        - Document::Step: content, duration (optional), reset-count (optional)

        IMPORTANT: The "rendered-content" attribute is READ-ONLY and automatically generated for Text and Step sections. Do not include it in your request - it will be ignored. When creating or updating sections, use only the "content" attribute with your HTML.

        The request body must contain a JSON object with the resource-type attribute.

        Example request (Text section):

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "resource-type": "Document::Text",
              "content": "
        This is new text content.
        "
            }
          }
        }

        Example request (Heading section):

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "resource-type": "Document::Heading",
              "content": "Chapter 1",
              "level": 1
            }
          }
        }

        Example request (Step section):

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "resource-type": "Document::Step",
              "content": "
        Perform this step.
        ",
              "duration": 5,
              "reset-count": false
            }
          }
        }

        Example request (Gallery section):

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "resource-type": "Document::Gallery"
            }
          }
        }

        Note: Step sections automatically create an associated gallery for images.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER DocumentId
        Required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document-sections
        - attributes (object):
          - content (string) - HTML content for Text and Step sections
          - duration (integer) - Duration in minutes for Step sections
          - id (integer) - Required identifier for updates
          - level (integer) - Heading level (1-6)
          - reset_count (boolean) - Whether to reset count for Step sections
          - resource_type (string) - Type of section resource (Document::Text, Document::Heading, Document::Gallery, Document::Step)
          - sort (integer) - Sort order of the section

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueDocumentSection -DocumentId 12345 -Data @{} -WhatIf

        Shows the POST request to the /documents/{document_id}/relationships/sections endpoint without sending it

    .NOTES
        Endpoint : POST /documents/{document_id}/relationships/sections

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentSections/New-ITGlueDocumentSection.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('document_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DocumentId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentSections\New-ITGlueDocumentSection.ps1' 165
#Region '.\Public\DocumentSections\Remove-ITGlueDocumentSection.ps1' -1

function Remove-ITGlueDocumentSection {
<#
    .SYNOPSIS
        Delete a section

    .DESCRIPTION
        The Remove-ITGlueDocumentSection cmdlet invokes the DELETE method of the /documents/{document_id}/relationships/sections/{id} endpoint (Delete a section)

        Deletes the specified section and its associated polymorphic resource.

        Note: Deleting a Gallery or Step section will also delete all associated images.

        Returns 204 No Content on successful deletion.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER DocumentId
        Required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueDocumentSection -DocumentId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /documents/{document_id}/relationships/sections/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /documents/{document_id}/relationships/sections/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentSections/Remove-ITGlueDocumentSection.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('document_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DocumentId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId', 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentSections\Remove-ITGlueDocumentSection.ps1' 85
#Region '.\Public\DocumentSections\Set-ITGlueDocumentSection.ps1' -1

function Set-ITGlueDocumentSection {
<#
    .SYNOPSIS
        Update a section

    .DESCRIPTION
        The Set-ITGlueDocumentSection cmdlet invokes the PATCH method of the /documents/{document_id}/relationships/sections/{id} endpoint (Update a section)

        Updates an existing section. Only attributes specific to the section's resource_type can be updated. The resource_type itself cannot be changed.

        A PATCH request does not require all attributes - only those you want to update. Any attributes you don't specify will remain unchanged.

        IMPORTANT: The "rendered-content" attribute is READ-ONLY and automatically generated. Do not attempt to include it in your update requests - it will be ignored. When updating content, use only the "content" attribute with your HTML, and the "rendered-content" will be automatically regenerated with processed inline image URLs.

        The request body must contain a JSON object, for example:

        Update Text section content:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "content": "
        Updated text content.
        "
            }
          }
        }

        Update Heading level and content:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "content": "Updated Heading",
              "level": 2
            }
          }
        }

        Update Step attributes:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "content": "
        Updated step instructions.
        ",
              "duration": 5,
              "reset-count": true
            }
          }
        }

        Update section sort order:

        {
          "data": {
            "type": "document-sections",
            "attributes": {
              "sort": 5
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER DocumentId
        Required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - document-sections
        - attributes (object):
          - content (string) - HTML content for Text and Step sections
          - duration (integer) - Duration in minutes for Step sections
          - id (integer) - Required identifier for updates
          - level (integer) - Heading level (1-6)
          - reset_count (boolean) - Whether to reset count for Step sections
          - resource_type (string) - Type of section resource (Document::Text, Document::Heading, Document::Gallery, Document::Step)
          - sort (integer) - Sort order of the section

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueDocumentSection -DocumentId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /documents/{document_id}/relationships/sections/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /documents/{document_id}/relationships/sections/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/DocumentSections/Set-ITGlueDocumentSection.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('document_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$DocumentId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/documents/$([System.Uri]::EscapeDataString($DocumentId))/relationships/sections/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'DocumentId', 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DocumentSections\Set-ITGlueDocumentSection.ps1' 162
#Region '.\Public\Domains\Get-ITGlueDomain.ps1' -1

function Get-ITGlueDomain {
<#
    .SYNOPSIS
        List all domains in your account / List all domains for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueDomain cmdlet invokes the GET method of the /domains endpoint (List all domains in your account)

        Returns a list of domains for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "domains",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/domains/1",
                "name": "happyfrog.itglue.com",
                "registrar-name": "MarkMonitor, Inc.",
                "notes": null,
                "expires-on": "2020-09-14T04:00:00.000Z",
                "updated-at": "2017-03-04T00:28:09.000Z"
              }
            },
            {
              "id": "2",
              "type": "domains",
              "attributes": {
                "organization-id": 3,
                "organization-name": "Kraken Techs",
                "resource-url": "https://example.com/2/domains/2",
                "name": "krakentechs.com",
                "registrar-name": "MarkMonitor Inc.",
                "notes": null,
                "expires-on": "2020-09-14T00:00:00.000Z",
                "updated-at": "2017-07-26T22:05:01.000Z"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueDomain cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/domains endpoint (List all domains for a particular organization)

        Returns a list of domains for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "domains",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/domains/1",
                "name": "happyfrog.itglue.com",
                "registrar-name": "MarkMonitor, Inc.",
                "notes": null,
                "expires-on": "2020-09-14T04:00:00.000Z",
                "updated-at": "2017-03-04T00:28:09.000Z"
              }
            },
            {
              "id": "2",
              "type": "domains",
              "attributes": {
                "organization-id": 3,
                "organization-name": "Kraken Techs",
                "resource-url": "https://example.com/2/domains/2",
                "name": "krakentechs.com",
                "registrar-name": "MarkMonitor Inc.",
                "notes": null,
                "expires-on": "2020-09-14T00:00:00.000Z",
                "updated-at": "2017-07-26T22:05:01.000Z"
              }
            }
          ]
        }

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'passwords', 'attachments', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'passwords', 'attachments', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

        Allowed values:
        'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueDomain

        Returns the result of the /domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -AllResults

        Returns every item from the /domains endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueDomain -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/domains endpoint

    .EXAMPLE
        Get-ITGlueDomain -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/domains endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /domains
        Endpoint : GET /organizations/{organization_id}/relationships/domains

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Domains/Get-ITGlueDomain.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('passwords', 'attachments', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/domains"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            default {
                $ResourceUri = "/domains"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Domains\Get-ITGlueDomain.ps1' 251
#Region '.\Public\Expirations\Get-ITGlueExpiration.ps1' -1

function Get-ITGlueExpiration {
<#
    .SYNOPSIS
        List all expirations in your account / List all expirations for a particular organization / Retrieve an expiration / Retrieve an expiration for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /expirations endpoint (List all expirations in your account)

        Returns a list of expirations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
              {
                  "id": "1",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:27.000Z",
                      "updated-at": "2019-01-10T12:24:27.000Z",
                      "resource-id": 1,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              },
              {
                  "id": "2",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:43.000Z",
                      "updated-at": "2019-01-10T12:24:43.000Z",
                      "resource-id": 2,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/expirations endpoint (List all expirations for a particular organization)

        Returns a list of expirations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
              {
                  "id": "1",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:27.000Z",
                      "updated-at": "2019-01-10T12:24:27.000Z",
                      "resource-id": 1,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              },
              {
                  "id": "2",
                  "type": "expirations",
                  "attributes": {
                      "organization-id": 1,
                      "organization-name": "Happy Frog",
                      "resource-url": "https://example.com/1/expirations/1",
                      "description": "Domain expiration",
                      "expiration-date": "2019-02-07T00:00:00.000Z",
                      "created-at": "2019-01-10T12:24:43.000Z",
                      "updated-at": "2019-01-10T12:24:43.000Z",
                      "resource-id": 2,
                      "resource-type": "Domain",
                      "resource-type-name": "Domain",
                      "resource-name": "example.com"
                  },
                  "relationships": {}
              }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /expirations/{id} endpoint (Retrieve an expiration)

        Returns a single expiration with the given ID or a single expiration for a specified organization.

        Example return value:

        {
          "data": {
                "id": "1",
                "type": "expirations",
                "attributes": {
                    "organization-id": 1,
                    "organization-name": "Happy Frog",
                    "resource-url": "https://example.com/1/expirations/1",
                    "description": "Domain expiration",
                    "expiration-date": "2019-02-07T00:00:00.000Z",
                    "created-at": "2019-01-10T12:24:27.000Z",
                    "updated-at": "2019-01-10T12:24:27.000Z",
                    "resource-id": 1,
                    "resource-type": "Domain",
                    "resource-type-name": "Domain",
                    "resource-name": "example.com"
                },
                "relationships": {}
            }
          }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueExpiration cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/expirations/{id} endpoint (Retrieve an expiration for a particular organization)

        Returns a single expiration with the given ID or a single expiration for a specified organization.

        Example return value:

        {
          "data": {
                "id": "1",
                "type": "expirations",
                "attributes": {
                    "organization-id": 1,
                    "organization-name": "Happy Frog",
                    "resource-url": "https://example.com/1/expirations/1",
                    "description": "Domain expiration",
                    "expiration-date": "2019-02-07T00:00:00.000Z",
                    "created-at": "2019-01-10T12:24:27.000Z",
                    "updated-at": "2019-01-10T12:24:27.000Z",
                    "resource-id": 1,
                    "resource-type": "Domain",
                    "resource-type-name": "Domain",
                    "resource-name": "example.com"
                },
                "relationships": {}
            }
          }

    .PARAMETER FilterDescription
        Notes: Comma separated values

    .PARAMETER FilterExpirationDate
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterRangeExpirationDate
        Notes: Comma separated values

        To filter on a specific range, supply two comma-separated values (e.g. "2, 10" is filtering for all that are greater than or equal to 2 and less than or equal to 10). Or, an asterisk ( * ) can filter on values either greater than or equal to (e.g. "2, *"), or less than or equal to ("*, 10")

    .PARAMETER FilterResourceId
        Notes: Comma separated values

    .PARAMETER FilterResourceName
        Notes: Comma separated values

    .PARAMETER FilterResourceTypeName
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'id', 'organization_id', 'expiration_date', 'created_at', 'updated_at'

        Allowed values:
        'id', '-id', 'organization_id', '-organization_id', 'expiration_date', '-expiration_date', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueExpiration

        Returns the result of the /expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -AllResults

        Returns every item from the /expirations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/expirations endpoint

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/expirations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueExpiration -Id 12345

        Returns the result of the /expirations/{id} endpoint

    .EXAMPLE
        Get-ITGlueExpiration -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/expirations/{id} endpoint

    .NOTES
        Endpoint : GET /expirations
        Endpoint : GET /organizations/{organization_id}/relationships/expirations
        Endpoint : GET /expirations/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/expirations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Expirations/Get-ITGlueExpiration.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterDescription,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterExpirationDate,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterRangeExpirationDate,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterResourceId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterResourceName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterResourceTypeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('id', '-id', 'organization_id', '-organization_id', 'expiration_date', '-expiration_date', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/expirations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterDescription' = 'filter[description]'; 'FilterExpirationDate' = 'filter[expiration_date]'; 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterRangeExpirationDate' = 'filter[range][expiration_date]'; 'FilterResourceId' = 'filter[resource_id]'; 'FilterResourceName' = 'filter[resource_name]'; 'FilterResourceTypeName' = 'filter[resource_type_name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/expirations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/expirations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/expirations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterDescription' = 'filter[description]'; 'FilterExpirationDate' = 'filter[expiration_date]'; 'FilterId' = 'filter[id]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterRangeExpirationDate' = 'filter[range][expiration_date]'; 'FilterResourceId' = 'filter[resource_id]'; 'FilterResourceName' = 'filter[resource_name]'; 'FilterResourceTypeName' = 'filter[resource_type_name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Expirations\Get-ITGlueExpiration.ps1' 381
#Region '.\Public\Exports\Get-ITGlueExport.ps1' -1

function Get-ITGlueExport {
<#
    .SYNOPSIS
        List all exports for current account / Retrieve a export

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueExport cmdlet invokes the GET method of the /exports endpoint (List all exports for current account)

        Returns a list of exports in your account.

        Example return value:

        {
          "data": [
            {
              "id": "2",
              "type": "exports",
              "attributes": {
                "organization-id": 7,
                "organization-name": "Happy Frog",
                "include-logs": false,
                "export-all": false,
                "encrypted-status": true,
                "download-url": "https://itglue.com/export.zip",
                "created-at": "2022-02-28T21:56:58.000Z",
                "updated-at": "2022-02-28T21:57:34.000Z"
              }
            },
            {
              "id": "3",
              "type": "exports",
              "attributes": {
                "organization-id": null,
                "organization-name": null,
                "include-logs": true,
                "export-all": true,
                "encrypted-status": false,
                "download-url": null,
                "created-at": "2022-03-01T03:52:43.000Z",
                "updated-at": "2022-03-01T03:52:43.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueExport cmdlet invokes the GET method of the /exports/{id} endpoint (Retrieve a export)

        'Retrieve a particular export for current account.'

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "exports",
            "attributes": {
              "organization-id": 7,
              "organization-name": "Happy Frog",
              "include-logs": false,
              "export-all": false,
              "encrypted-status": true,
              "download-url": "https://itglue.com/export.zip",
              "created-at": "2022-02-28T21:56:58.000Z",
              "updated-at": "2022-02-28T21:57:34.000Z"
            }
          }
        }

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

        Allowed values:
        'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueExport

        Returns the result of the /exports endpoint

    .EXAMPLE
        Get-ITGlueExport -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /exports endpoint

    .EXAMPLE
        Get-ITGlueExport -AllResults

        Returns every item from the /exports endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueExport -Id 12345

        Returns the result of the /exports/{id} endpoint

    .NOTES
        Endpoint : GET /exports
        Endpoint : GET /exports/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Exports/Get-ITGlueExport.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [string]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/exports/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/exports"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Exports\Get-ITGlueExport.ps1' 202
#Region '.\Public\Exports\New-ITGlueExport.ps1' -1

function New-ITGlueExport {
<#
    .SYNOPSIS
        Create a exports

    .DESCRIPTION
        The New-ITGlueExport cmdlet invokes the POST method of the /exports endpoint (Create a exports)

        Creates a new export under the current account. The new export will be for a single organization if organization_id is specified; otherwise The new export will be for all organizations of the current account. Returns the created export record if successful.

        The actual export attachment will be created later after the export record is created. Please check back using show endpoint, you will see a downloadable url when the record shows done.

        NOTE: The following fields are only available with the feature flag 'export_password_and_granular_assets' enabled:

        - core-assets-types
        - flexible-assets-types
        - all-flexible-assets
        - include-passwords

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "exports",
            "attributes": {
              "organization-id": 1,
              "include-logs": true,
              "zip-password": "password",
              "core-assets-types": [
                "contacts",
                "configurations",
                "documents",
                "domains",
                "locations",
                "passwords",
                "ssl_certificates"
              ],
              "flexible-assets-types": [1, 2, 3, 4],
              "all-flexible-assets": false,
              "include-passwords": true
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - exports
        - attributes (object):
          - all_flexible_assets (boolean) - Defaults to false if not provided
          - core_assets_types (array) - Contains strings types of core assets which should be included into export, Nil if not provided.
          - flexible_assets_types (array) - Contains ids of flexible assets which should be included into export, Nil if not provided.
          - include_logs (boolean) - Defaults to false if not provided
          - include_passwords (boolean) - Defaults to false if not provided
          - organization_id (integer)
          - zip_password (string)

    .PARAMETER OrganizationId
        The ID of the organization to export, when not defined the entire account is exported

        Sets the organization-id attribute of the request body when -Data is not used

    .PARAMETER IncludeLogs
        Includes the logs in the export

        Sets the include-logs attribute of the request body when -Data is not used

    .PARAMETER ZipPassword
        The password of the exported zip file

        Sets the zip-password attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueExport -Data @{} -WhatIf

        Shows the POST request to the /exports endpoint without sending it

    .NOTES
        Endpoint : POST /exports

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Exports/New-ITGlueExport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [switch]$IncludeLogs,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ZipPassword,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/exports"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data', 'OrganizationId', 'IncludeLogs', 'ZipPassword'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('OrganizationId')) { $Attributes['organization-id'] = $OrganizationId }
            if ($PSBoundParameters.ContainsKey('IncludeLogs')) { $Attributes['include-logs'] = $IncludeLogs.IsPresent }
            if ($PSBoundParameters.ContainsKey('ZipPassword')) { $Attributes['zip-password'] = $ZipPassword }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -OrganizationId, -IncludeLogs, -ZipPassword" }
            $HasData = $true
            $RequestData = @{ type = 'exports'; attributes = $Attributes }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Exports\New-ITGlueExport.ps1' 158
#Region '.\Public\Exports\Remove-ITGlueExport.ps1' -1

function Remove-ITGlueExport {
<#
    .SYNOPSIS
        Delete a exports

    .DESCRIPTION
        The Remove-ITGlueExport cmdlet invokes the DELETE method of the /exports/{id} endpoint (Delete a exports)

        Delete an export. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueExport -Id 12345 -WhatIf

        Shows the DELETE request to the /exports/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /exports/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Exports/Remove-ITGlueExport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/exports/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Exports\Remove-ITGlueExport.ps1' 73
#Region '.\Public\FlexibleAssetFields\Get-ITGlueFlexibleAssetField.ps1' -1

function Get-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        List all flexible asset fields for a particular flexible asset type / Retrieve a flexible asset field

    .DESCRIPTION
        Parameter set [ ByFlexibleAssetType ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint (List all flexible asset fields for a particular flexible asset type)

        Returns a list of fields for the specified flexible asset type.

        Example return value:

        {
          "data": [
            {
              "id": "401",
              "type": "flexible-asset-fields",
              "attributes": {
                  "flexible-asset-type-id": 33,
                  "order": 1,
                  "name": "Domains",
                  "kind": "Tag",
                  "hint": "Tag accepted domains for this email system",
                  "decimals": 0,
                  "default-value": "default text",
                  "tag-type": "Domains",
                  "required": true,
                  "use-for-title": false,
                  "expiration": false,
                  "show-in-list": true,
                  "name-key": "domains",
                  "created-at": "2017-10-22T00:03:48.000Z",
                  "updated-at": "2017-10-22T00:06:17.000Z"
              },
                "relationships": {
                  "flexible-asset-type": {
                    "data": {
                      "id": "33",
                      "type": "flexible-asset-types"
                    }
                  }
                }
              }
            ]
          }

        Parameter set [ ById ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_fields/{id} endpoint (Retrieve a flexible asset field)

        Returns the details of an existing field.

        Example return value:

        {
          "data": {
            "id": "401",
            "type": "flexible-asset-fields",
            "attributes": {
              "flexible-asset-type-id": 33,
              "order": 1,
              "name": "Domains",
              "kind": "Tag",
              "hint": "Tag accepted domains for this email system",
              "decimals": 0,
              "default-value": "default text",
              "tag-type": "Domains",
              "required": true,
              "use-for-title": false,
              "expiration": false,
              "show-in-list": true,
              "name-key": "domains",
              "created-at": "2017-10-22T00:03:48.000Z",
              "updated-at": "2017-10-22T00:06:17.000Z"
            },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            }
          }

        Parameter set [ ByFlexibleAssetTypeById ] - The Get-ITGlueFlexibleAssetField cmdlet invokes the GET method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Retrieve a flexible asset field)

        Returns the details of an existing field.

        Example return value:

        {
          "data": {
            "id": "401",
            "type": "flexible-asset-fields",
            "attributes": {
              "flexible-asset-type-id": 33,
              "order": 1,
              "name": "Domains",
              "kind": "Tag",
              "hint": "Tag accepted domains for this email system",
              "decimals": 0,
              "default-value": "default text",
              "tag-type": "Domains",
              "required": true,
              "use-for-title": false,
              "expiration": false,
              "show-in-list": true,
              "name-key": "domains",
              "created-at": "2017-10-22T00:03:48.000Z",
              "updated-at": "2017-10-22T00:06:17.000Z"
            },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            }
          }

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'remote_asset_field'

        Allowed values:
        'remote_asset_field'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at', 'updated_at'

        Allowed values:
        'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345

        Returns the result of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -AllResults

        Returns every item from the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -Id 12345

        Returns the result of the /flexible_asset_fields/{id} endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345

        Returns the result of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint

    .NOTES
        Endpoint : GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields
        Endpoint : GET /flexible_asset_fields/{id}
        Endpoint : GET /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Get-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByFlexibleAssetType')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetType')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateSet('remote_asset_field')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [ValidateSet('created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByFlexibleAssetType')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByFlexibleAssetTypeById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Id'
            }
            default {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId' -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetFields\Get-ITGlueFlexibleAssetField.ps1' 282
#Region '.\Public\FlexibleAssetFields\New-ITGlueFlexibleAssetField.ps1' -1

function New-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        Create a flexible asset field / Create a flexible asset field for a particular flexible asset type

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueFlexibleAssetField cmdlet invokes the POST method of the /flexible_asset_fields endpoint (Create a flexible asset field)

        Creates a new field under the flexible asset type specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple fields to a flexible asset type in bulk.

        The request body must contain a JSON object, for example: To create a single field:

        {
          "data": {
            "type": "flexible-asset-fields",
            "attributes":  {
              "name": "Type",
              "order": 2,
              "kind": "Select",
              "required": true,
              "hint": "Select the email platform",
              "default-value": "Office 365\nExchange 2016\nExchange 2013\nExchange 2010\nPOP/IMAP",
              "use-for-title": true,
              "show-in-list": true
            }
          }
        }

        To create multiple fields in bulk (only supported for nested route):

        {
          "data": [
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Email Servers",
                "order": 3,
                "kind": "Tag",
                "required": false,
                "hint": "Tag server(s) participating in email delivery",
                "tag-type": "Configurations",
                "use-for-title": false,
                "show-in-list": true
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Location",
                "order": 4,
                "kind": "Select",
                "hint": "Where is the email hosted",
                "default-value": "Cloud\nOn-Premises",
                "required": false,
                "use-for-title": false,
                "show-in-list": false
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Inbound Delivery",
                "order": 5,
                "kind": "Select",
                "hint": "How is inbound email delivered",
                "default-value": "Office 365\nGoogle\nProofpoint\nMimecast\nReflexion",
                "required": false,
                "use-for-title": false,
                "show-in-list": true
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Webmail URL",
                "order": 6,
                "kind": "Text",
                "required": false,
                "use-for-title": false,
                "show-in-list": true
              }
            }
          ]
        }

        Parameter set [ ByFlexibleAssetType ] - The New-ITGlueFlexibleAssetField cmdlet invokes the POST method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint (Create a flexible asset field for a particular flexible asset type)

        Creates a new field under the flexible asset type specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple fields to a flexible asset type in bulk.

        The request body must contain a JSON object, for example: To create a single field:

        {
          "data": {
            "type": "flexible-asset-fields",
            "attributes":  {
              "name": "Type",
              "order": 2,
              "kind": "Select",
              "required": true,
              "hint": "Select the email platform",
              "default-value": "Office 365\nExchange 2016\nExchange 2013\nExchange 2010\nPOP/IMAP",
              "use-for-title": true,
              "show-in-list": true
            }
          }
        }

        To create multiple fields in bulk (only supported for nested route):

        {
          "data": [
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Email Servers",
                "order": 3,
                "kind": "Tag",
                "required": false,
                "hint": "Tag server(s) participating in email delivery",
                "tag-type": "Configurations",
                "use-for-title": false,
                "show-in-list": true
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Location",
                "order": 4,
                "kind": "Select",
                "hint": "Where is the email hosted",
                "default-value": "Cloud\nOn-Premises",
                "required": false,
                "use-for-title": false,
                "show-in-list": false
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Inbound Delivery",
                "order": 5,
                "kind": "Select",
                "hint": "How is inbound email delivered",
                "default-value": "Office 365\nGoogle\nProofpoint\nMimecast\nReflexion",
                "required": false,
                "use-for-title": false,
                "show-in-list": true
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "name": "Webmail URL",
                "order": 6,
                "kind": "Text",
                "required": false,
                "use-for-title": false,
                "show-in-list": true
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_asset_fields
        - attributes (object):
          - decimals (integer) - A non-negative required value if field type is Number or Percent
          - default_value (string) - Required if field type is Select
          - expiration (boolean)
          - flexible_asset_type_id (integer) - Not required when using nested relationship routes
          - hint (string)
          - id (integer) - Required identifier for updates
          - kind (string) - Kind cannot be changed once there are traits created for the field
          - name (string)
          - order (integer)
          - required (boolean) - Indicates if the field is required for the flexible asset; it will be set to false if the field type is Header
          - show_in_list (boolean)
          - tag_type (string)
          - use_for_title (boolean) - Indicates if the field name should be added to the flexible asset name; it will be set to false if the field type is one of: Checkbox, Header, Number, Passwo...

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueFlexibleAssetField -Data @{} -WhatIf

        Shows the POST request to the /flexible_asset_fields endpoint without sending it

    .EXAMPLE
        New-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Data @{} -WhatIf

        Shows the POST request to the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields endpoint without sending it

    .NOTES
        Endpoint : POST /flexible_asset_fields
        Endpoint : POST /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/New-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetType')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByFlexibleAssetType')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByFlexibleAssetType' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/flexible_asset_fields"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetFields\New-ITGlueFlexibleAssetField.ps1' 274
#Region '.\Public\FlexibleAssetFields\Remove-ITGlueFlexibleAssetField.ps1' -1

function Remove-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        Delete a flexible asset field

    .DESCRIPTION
        Parameter set [ ById ] - The Remove-ITGlueFlexibleAssetField cmdlet invokes the DELETE method of the /flexible_asset_fields/{id} endpoint (Delete a flexible asset field)

        Destroys a single flexible asset field with its ID. Returns a 204 status code if successful. Note that this action will cause data loss if the field is already in use.

        Parameter set [ ByFlexibleAssetTypeById ] - The Remove-ITGlueFlexibleAssetField cmdlet invokes the DELETE method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Delete a flexible asset field)

        Destroys a single flexible asset field with its ID. Returns a 204 status code if successful. Note that this action will cause data loss if the field is already in use.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueFlexibleAssetField -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_asset_fields/{id} endpoint without sending it

    .EXAMPLE
        Remove-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /flexible_asset_fields/{id}
        Endpoint : DELETE /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Remove-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByFlexibleAssetTypeById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Id'
            }
            default {
                $ResourceUri = "/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetFields\Remove-ITGlueFlexibleAssetField.ps1' 100
#Region '.\Public\FlexibleAssetFields\Set-ITGlueFlexibleAssetField.ps1' -1

function Set-ITGlueFlexibleAssetField {
<#
    .SYNOPSIS
        Update multiple flexible asset fields / Update a flexible asset field

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueFlexibleAssetField cmdlet invokes the PATCH method of the /flexible_asset_fields endpoint (Update multiple flexible asset fields)

        Updates a list of fields, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 error if trying to change the kind attribute of fields that are already in use.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "id": 402,
                "order": 2,
                "name": "Type",
                "kind": "Select",
                "hint": "Select the email platform",
                "default-value": "Office 365\nExchange 2016\nExchange 2013\nExchange 2010"
              }
            },
            {
              "type": "flexible-asset-fields",
              "attributes":  {
                "id": 403,
                "order": 5,
                "name": "Inbound Delivery",
                "hint": "test text field bulk updated",
                "default-value": "Office 365\nGoogle\nProofpoint",
                "use-for-title": true
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueFlexibleAssetField cmdlet invokes the PATCH method of the /flexible_asset_fields/{id} endpoint (Update a flexible asset field)

        Updates the details of an existing field. Returns 422 error if trying to change the kind attribute of fields that are already in use.

        A PATCH request does not require that the entire object resource be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-asset-fields",
            "attributes":  {
              "name": "Webmail Acccess URL",
              "required": true,
              "hint": "URL used to sign in to webmail"
            }
          }
        }

        Parameter set [ ByFlexibleAssetTypeById ] - The Set-ITGlueFlexibleAssetField cmdlet invokes the PATCH method of the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint (Update a flexible asset field)

        Updates the details of an existing field. Returns 422 error if trying to change the kind attribute of fields that are already in use.

        A PATCH request does not require that the entire object resource be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-asset-fields",
            "attributes":  {
              "name": "Webmail Acccess URL",
              "required": true,
              "hint": "URL used to sign in to webmail"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_asset_fields
        - attributes (object):
          - decimals (integer) - A non-negative required value if field type is Number or Percent
          - default_value (string) - Required if field type is Select
          - expiration (boolean)
          - flexible_asset_type_id (integer) - Not required when using nested relationship routes
          - hint (string)
          - id (integer) - Required identifier for updates
          - kind (string) - Kind cannot be changed once there are traits created for the field
          - name (string)
          - order (integer)
          - required (boolean) - Indicates if the field is required for the flexible asset; it will be set to false if the field type is Header
          - show_in_list (boolean)
          - tag_type (string)
          - use_for_title (boolean) - Indicates if the field name should be added to the flexible asset name; it will be set to false if the field type is one of: Checkbox, Header, Number, Passwo...

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER FlexibleAssetTypeId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueFlexibleAssetField -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_fields endpoint without sending it

    .EXAMPLE
        Set-ITGlueFlexibleAssetField -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_fields/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueFlexibleAssetField -FlexibleAssetTypeId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /flexible_asset_fields
        Endpoint : PATCH /flexible_asset_fields/{id}
        Endpoint : PATCH /flexible_asset_types/{flexible_asset_type_id}/relationships/flexible_asset_fields/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetFields/Set-ITGlueFlexibleAssetField.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [Alias('flexible_asset_type_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$FlexibleAssetTypeId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByFlexibleAssetTypeById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByFlexibleAssetTypeById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($FlexibleAssetTypeId))/relationships/flexible_asset_fields/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'FlexibleAssetTypeId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/flexible_asset_fields"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetFields\Set-ITGlueFlexibleAssetField.ps1' 215
#Region '.\Public\FlexibleAssets\Get-ITGlueFlexibleAsset.ps1' -1

function Get-ITGlueFlexibleAsset {
<#
    .SYNOPSIS
        List all flexible assets for a specific flexible asset type ID / Retrieve a flexible asset

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueFlexibleAsset cmdlet invokes the GET method of the /flexible_assets endpoint (List all flexible assets for a specific flexible asset type ID)

        Returns a list of flexible assets based on the unique ID of the flexible asset type.

        Example return value:

        {
          "data": {
            "id": "401",
            "type": "flexible-assets",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "http://happyfrog.itglue.com/2/assets/33-email/records/401",
              "restricted": false,
              "my-glue": false,
              "flexible-asset-type-id": 33,
              "flexible-asset-type-name": "Email",
              "name": "Exchange 2013",
              "traits": {
                "type": "Exchange 2013",
                "domains": {
                  "type": "Domains",
                  "values": [
                    {
                      "id": 347287,
                      "name": "happyfrog.itglue.com",
                      "organization-name": "Happy Frog"
                    }
                  ]
                },
                "email-servers": {
                  "type": "Configurations",
                  "values": [
                    {
                      "id": 11303436,
                      "name": "HF-SF-EXCH01 (Exchange)",
                      "hostname": "HF-SF-EXCH01 (Exchange)",
                      "organization-name": "Happy Frog",
                      "configuration-type-name": "Managed Server"
                    }
                  ]
                },
                "location": "On-Premises",
                "inbound-delivery": "Office 365",
                "webmail-url": "https://email.example.com",
              },
              "archived": false,
              "created-at": "2017-07-28T00:53:02.000Z",
              "updated-at": "2017-07-28T00:53:03.000Z"
            }
          }
        }

        Parameter set [ ById ] - The Get-ITGlueFlexibleAsset cmdlet invokes the GET method of the /flexible_assets/{id} endpoint (Retrieve a flexible asset)

        Returns the details of an existing flexible asset.

        The following example demonstrates a return value for a request with the 'attachments' parameter included:

        {
          "data": {
            "id": "401",
            "type": "flexible-assets",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "http://happyfrog.itglue.com/2/assets/33-email/records/401",
              "restricted": false,
              "my-glue": false,
              "flexible-asset-type-id": 33,
              "flexible-asset-type-name": "Email",
              "name": "Exchange 2013",
              "traits": {
                "type": "Exchange 2013",
                "domains": {
                  "type": "Domains",
                  "values": [
                    {
                      "id": 347287,
                      "name": "happyfrog.itglue.com",
                      "organization-name": "Happy Frog"
                    }
                  ]
                },
                "email-servers": {
                  "type": "Configurations",
                  "values": [
                    {
                      "id": 11303436,
                      "name": "HF-SF-EXCH01 (Exchange)",
                      "hostname": "HF-SF-EXCH01 (Exchange)",
                      "organization-name": "Happy Frog",
                      "configuration-type-name": "Managed Server"
                    }
                  ]
                },
                "location": "On-Premises",
                "inbound-delivery": "Office 365",
                "webmail-url": "https://email.example.com"
              },
              "archived": false,
              "created-at": "2017-07-28T00:53:02.000Z",
              "updated-at": "2017-07-28T00:53:03.000Z"
            },
            "relationships": {
              "attachments": {
                "data": [
                  {
                    "id": "1279",
                    "type": "attachments"
                  }
                ]
              }
            }
          ],
          "included": [
              {
                "id": "1279",
                "type": "attachments",
                "attributes": {
                  "name": "exchange_server_2013_operation_guideV3.pdf",
                  "attachment-file-name": "exchange_server_2013_operation_guideV3.pdf",
                  "attachment-content-type": "application/pdf",
                  "attachment-file-size": 314368,
                  "ext": "pdf",
                  "viewable": false,
                  "download-url": "http://happyfrog.itglue.com/attachments/1279",
                  "created-at": "2018-03-01T23:14:18.000Z",
                  "updated-at": "2018-03-01T23:14:18.000Z"
                }
              }
            ]
          }
        }

    .PARAMETER FilterFlexibleAssetTypeId
        Filter by flexible asset type id

    .PARAMETER FilterName
        Filter by name

    .PARAMETER FilterOrganizationId
        Filter by organization id

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'distinct_remote_assets', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'distinct_remote_assets', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueFlexibleAsset -FilterFlexibleAssetTypeId 12345

        Returns the result of the /flexible_assets endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAsset -FilterFlexibleAssetTypeId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /flexible_assets endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAsset -FilterFlexibleAssetTypeId 12345 -AllResults

        Returns every item from the /flexible_assets endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueFlexibleAsset -Id 12345

        Returns the result of the /flexible_assets/{id} endpoint

    .NOTES
        Endpoint : GET /flexible_assets
        Endpoint : GET /flexible_assets/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Get-ITGlueFlexibleAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'List')]
        [int64]$FilterFlexibleAssetTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [ValidateSet('adapters_resources', 'distinct_remote_assets', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/flexible_assets/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterFlexibleAssetTypeId' = 'filter[flexible-asset-type-id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization-id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssets\Get-ITGlueFlexibleAsset.ps1' 295
#Region '.\Public\FlexibleAssets\New-ITGlueFlexibleAsset.ps1' -1

function New-ITGlueFlexibleAsset {
<#
    .SYNOPSIS
        Create a flexible asset

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueFlexibleAsset cmdlet invokes the POST method of the /flexible_assets endpoint (Create a flexible asset)

        Creates a new flexible asset.

        If there are any required fields in the flexible asset type, they will need to be included in the request.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-assets",
            "attributes": {
              "organization-id": 2,
              "flexible-asset-type-id": 33,
              "archived": true,
              "traits": {
                "domains": 569,
                "type": "Exchange 2013",
                "email-servers": 457,
                "location": "On-Premises",
                "inbound-delivery": "Office 365",
                "webmail-url": "https://email.example.com"
              }
            }
          }
        }

        To create multiple flexible assets, the JSON object will look something like:

        {
          "data": [
            {
              "type": "flexible-assets",
              "attributes": {
                "flexible-asset-type-id": 23,
                "traits": {
                  "trait1": "some text value",
                  "trait2": "some another text value"
                }
              }
            },
            {
              "type": "flexible-assets",
              "attributes": {
                "flexible-asset-type-id": 23,
                "traits": {
                  "trait1": "some text value",
                  "trait2": "some another text value"
                }
              }
            }
          ]
        }

        Bulk creation works only with nested route

        Files can be encoded and passed in JSON format for direct upload to a flexible asset with an Upload field. The file has to be strict encoded. You need to convert it using something like [www.freeformatter.com/base64-encoder.html](https://www.freeformatter.com/base64-encoder.html). This produces a string of text that goes into the 'content' field. For example:

        "traits": {
          "file": {
            "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
            "file_name": "test.png"
          }
        }

        Multipart requests can also be used when POST/PATCH flexible assets with uploaded file. Here is a sample curl request:

        curl -v \
        -H "Content-Type: multipart/form-data" \
        -H "x-api-key: ITG.**************************" \
        -X POST \
        -F "data[type]=flexible-assets" \
        -F "data[attributes][organization-id]=2" \
        -F "data[attributes][flexible-asset-type-id]=30" \
        -F "data[attributes][traits][file]=@test.png" \
        http://api.itglue.com/api/flexible_assets

        Parameter set [ ByOrganization ] - The New-ITGlueFlexibleAsset cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/flexible_assets endpoint (Create a flexible asset)

        Creates a new flexible asset.

        If there are any required fields in the flexible asset type, they will need to be included in the request.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-assets",
            "attributes": {
              "organization-id": 2,
              "flexible-asset-type-id": 33,
              "archived": true,
              "traits": {
                "domains": 569,
                "type": "Exchange 2013",
                "email-servers": 457,
                "location": "On-Premises",
                "inbound-delivery": "Office 365",
                "webmail-url": "https://email.example.com"
              }
            }
          }
        }

        To create multiple flexible assets, the JSON object will look something like:

        {
          "data": [
            {
              "type": "flexible-assets",
              "attributes": {
                "flexible-asset-type-id": 23,
                "traits": {
                  "trait1": "some text value",
                  "trait2": "some another text value"
                }
              }
            },
            {
              "type": "flexible-assets",
              "attributes": {
                "flexible-asset-type-id": 23,
                "traits": {
                  "trait1": "some text value",
                  "trait2": "some another text value"
                }
              }
            }
          ]
        }

        Bulk creation works only with nested route

        Files can be encoded and passed in JSON format for direct upload to a flexible asset with an Upload field. The file has to be strict encoded. You need to convert it using something like [www.freeformatter.com/base64-encoder.html](https://www.freeformatter.com/base64-encoder.html). This produces a string of text that goes into the 'content' field. For example:

        "traits": {
          "file": {
            "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
            "file_name": "test.png"
          }
        }

        Multipart requests can also be used when POST/PATCH flexible assets with uploaded file. Here is a sample curl request:

        curl -v \
        -H "Content-Type: multipart/form-data" \
        -H "x-api-key: ITG.**************************" \
        -X POST \
        -F "data[type]=flexible-assets" \
        -F "data[attributes][organization-id]=2" \
        -F "data[attributes][flexible-asset-type-id]=30" \
        -F "data[attributes][traits][file]=@test.png" \
        http://api.itglue.com/api/flexible_assets

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_assets
        - attributes (object):
          - archived (boolean)
          - flexible_asset_type_id (integer)
          - organization_id (integer)
          - restricted (boolean)
          - traits (object) - A hash of key value pairs for the traits of this asset. Values can be arrays. The key has to be an available field key from the specified flexible asset type.

    .PARAMETER OrganizationId
        Defines the ID of the organization

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueFlexibleAsset -Data @{} -WhatIf

        Shows the POST request to the /flexible_assets endpoint without sending it

    .EXAMPLE
        New-ITGlueFlexibleAsset -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/flexible_assets endpoint without sending it

    .NOTES
        Endpoint : POST /flexible_assets
        Endpoint : POST /organizations/{organization_id}/relationships/flexible_assets

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/New-ITGlueFlexibleAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssets\New-ITGlueFlexibleAsset.ps1' 262
#Region '.\Public\FlexibleAssets\Remove-ITGlueFlexibleAsset.ps1' -1

function Remove-ITGlueFlexibleAsset {
<#
    .SYNOPSIS
        Delete multiple flexible assets / Delete a flexible asset

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueFlexibleAsset cmdlet invokes the DELETE method of the /flexible_assets endpoint (Delete multiple flexible assets)

        Deletes one or more specified flexible assets. Returns the deleted flexible assets and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "flexible-assets",
              "attributes": {
                  "id": 2
              }
            },
            {
              "type": "flexible-assets",
              "attributes": {
                  "id": 4
              }
            }
          ]
        }

        Parameter set [ ById ] - The Remove-ITGlueFlexibleAsset cmdlet invokes the DELETE method of the /flexible_assets/{id} endpoint (Delete a flexible asset)

        Destroys a single flexible asset with its ID. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_assets
        - attributes (object):
          - id (integer)

    .PARAMETER FilterFlexibleAssetTypeId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueFlexibleAsset -Data @{} -FilterFlexibleAssetTypeId 12345 -FilterOrganizationId 12345 -WhatIf

        Shows the DELETE request to the /flexible_assets endpoint without sending it

    .EXAMPLE
        Remove-ITGlueFlexibleAsset -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_assets/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /flexible_assets
        Endpoint : DELETE /flexible_assets/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Remove-ITGlueFlexibleAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [object]$Data,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [int64]$FilterFlexibleAssetTypeId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [string]$FilterName,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/flexible_assets/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterFlexibleAssetTypeId' = 'filter[flexible_asset_type_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssets\Remove-ITGlueFlexibleAsset.ps1' 160
#Region '.\Public\FlexibleAssets\Set-ITGlueFlexibleAsset.ps1' -1

function Set-ITGlueFlexibleAsset {
<#
    .SYNOPSIS
        Update multiple flexible assets / Update a flexible asset

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueFlexibleAsset cmdlet invokes the PATCH method of the /flexible_assets endpoint (Update multiple flexible assets)

        Updates a list of flexible assets, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        Any traits you don't specify will be deleted. Passing a null value will also delete a trait's value.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "flexible-assets",
              "attributes": {
                "id": 72,
                "traits": {
                  "name-field": "updated value"
                }
              }
            },
            {
              "type": "flexible-assets",
              "attributes": {
                "id": 73,
                "archived": true,
                "traits": {
                  "name-field": "updated value"
                }
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueFlexibleAsset cmdlet invokes the PATCH method of the /flexible_assets/{id} endpoint (Update a flexible asset)

        Updates a flexible asset in your account.

        Any traits you don't specify will be deleted. Passing a null value will also delete a trait's value.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible-assets",
            "attributes": {
              "archived": true,
              "traits": {
                "domains": 569,
                "type": "Exchange 2016",
                "email-servers": [457, 676],
                "location": "On-Premises",
                "inbound-delivery": "Office 365",
                "webmail-url": "https://email.example.com"
              }
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_assets
        - attributes (object):
          - archived (boolean)
          - id (integer) - Required identifier for bulk updates
          - organization_id (integer)
          - restricted (boolean)
          - traits (object) - A hash of key value pairs for the traits of this asset. Values can be arrays. The key has to be an available field key from the specified flexible asset type.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueFlexibleAsset -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_assets endpoint without sending it

    .EXAMPLE
        Set-ITGlueFlexibleAsset -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_assets/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /flexible_assets
        Endpoint : PATCH /flexible_assets/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssets/Set-ITGlueFlexibleAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/flexible_assets/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/flexible_assets"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssets\Set-ITGlueFlexibleAsset.ps1' 166
#Region '.\Public\FlexibleAssetTypes\Get-ITGlueFlexibleAssetType.ps1' -1

function Get-ITGlueFlexibleAssetType {
<#
    .SYNOPSIS
        List all flexible asset types / Retrieve a flexible asset type

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueFlexibleAssetType cmdlet invokes the GET method of the /flexible_asset_types endpoint (List all flexible asset types)

        Returns a list of flexible asset types in your account.

        Example return value:

        {
          "data": [
            {
              "id": "33",
              "type": "flexible-asset-types",
              "attributes": {
                "name": "Email",
                "description": "Email Platform Information",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z",
                "icon": "envelope",
                "show-in-menu": true
              },
              "relationships": {
                "flexible-asset-fields": {
                  "data": [
                    {
                        "id": "401",
                        "type": "flexible-asset-fields"
                    },
                    {
                        "id": "402",
                        "type": "flexible-asset-fields"
                    }
                  ]
                }
              }
            },
            {
              "id": "34",
              "type": "flexible-asset-types",
              "attributes": {
                "name": "File Sharing",
                "description": "Network File Shares",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z",
                "icon": "file",
                "show-in-menu": true
              },
              "relationships": {
                "flexible-asset-fields": {
                  "data": [
                    {
                        "id": "425",
                        "type": "flexible-asset-fields"
                    },
                    {
                        "id": "426",
                        "type": "flexible-asset-fields"
                    }
                  ]
                }
              }
            },
            {
              "id": "35",
              "type": "flexible-asset-types",
              "attributes": {
                "name": "LAN",
                "description": "LAN Configuration",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z",
                "icon": "arrows",
                "show-in-menu": true
              },
              "relationships": {
                "flexible-asset-fields": {
                  "data": [
                    {
                        "id": "490",
                        "type": "flexible-asset-fields"
                    },
                    {
                        "id": "491",
                        "type": "flexible-asset-fields"
                    }
                  ]
                }
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueFlexibleAssetType cmdlet invokes the GET method of the /flexible_asset_types/{id} endpoint (Retrieve a flexible asset type)

        Returns the details of an existing flexible asset type.

        The following example demonstrates a return value for a request with the 'flexible_asset_fields' parameter included :

        {
          "data": {
            "id": "33",
            "type": "flexible-asset-types",
            "attributes": {
              "name": "Email",
              "description": "Email Platform Information",
              "created-at": "2017-07-27T16:20:43.000Z",
              "updated-at": "2017-07-27T16:20:43.000Z",
              "icon": "envelope",
              "show-in-menu": true
            },
            "relationships": {
              "flexible-asset-fields": {
                "data": [
                  {
                      "id": "401",
                      "type": "flexible-asset-fields"
                  },
                  {
                      "id": "402",
                      "type": "flexible-asset-fields"
                  },
                  {
                      "id": "403",
                      "type": "flexible-asset-fields"
                  },
                  {
                      "id": "404",
                      "type": "flexible-asset-fields"
                  },
                  {
                      "id": "405",
                      "type": "flexible-asset-fields"
                  },
                  {
                      "id": "406",
                      "type": "flexible-asset-fields"
                  }
                ]
              }
            }
          },
          "included": [
            {
              "id": 401,
              "type": "flexible-asset-fields",
              "attributes": {
                "flexible-asset-type-id": 33,
                "order": 1,
                "name": "Domains",
                "kind": "Tag",
                "hint": "Tag accepted domains for this email system",
                "decimals": 0,
                "default-value": null,
                "tag-type": "Domains",
                "required": true,
                "use-for-title": false,
                "expiration": false,
                "show-in-list": true,
                "name-key": "domains",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z"
              },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            },
            {
              "id": 402,
              "type": "flexible-asset-fields",
              "attributes": {
                "flexible-asset-type-id": 33,
                "order": 2,
                "name": "Type",
                "kind": "Select",
                "hint": "Select the email platform",
                "decimals": 0,
                "default-value": "Office 365\nExchange 2016\nExchange 2013\nGoogle Apps\nPOP/IMAP",
                "tag-type": null,
                "required": true,
                "use-for-title": true,
                "expiration": false,
                "show-in-list": true,
                "name-key": "type",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z"
              },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            },
            {
              "id": 403,
              "type": "flexible-asset-fields",
              "attributes": {
                "flexible-asset-type-id": 33,
                "order": 3,
                "name": "Email Servers",
                "kind": "Tag",
                "hint": "Tag server(s) participating in email delivery",
                "decimals": 0,
                "default-value": null,
                "tag-type": "Configurations",
                "required": false,
                "use-for-title": false,
                "expiration": false,
                "show-in-list": true,
                "name-key": "email-servers",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z"
              },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            },
            {
              "id": 404,
              "type": "flexible-asset-fields",
              "attributes": {
                "flexible-asset-type-id": 33,
                "order": 4,
                "name": "Location",
                "kind": "Select",
                "hint": "Where is email hosted",
                "decimals": 0,
                "default-value": "Cloud\nOn-Premises",
                "tag-type": null,
                "required": false,
                "use-for-title": false,
                "expiration": false,
                "show-in-list": true,
                "name-key": "location",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z"
              },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            },
            {
              "id": 405,
              "type": "flexible-asset-fields",
              "attributes": {
                "flexible-asset-type-id": 33,
                "order": 5,
                "name": "Inbound Delivery",
                "kind": "Select",
                "hint": "How is inbound email delivered",
                "decimals": 0,
                "default-value": "Office 365\nGoogle\nProofpoint\nMimecast\nReflexion",
                "tag-type": null,
                "required": false,
                "use-for-title": false,
                "expiration": false,
                "show-in-list": true,
                "name-key": "inbound-delivery",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z"
              },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            },
            {
              "id": 406,
              "type": "flexible-asset-fields",
              "attributes": {
                "flexible-asset-type-id": 33,
                "order": 6,
                "name": "Webmail URL",
                "kind": "Text",
                "hint": null,
                "decimals": 0,
                "default-value": null,
                "tag-type": null,
                "required": false,
                "use-for-title": false,
                "expiration": false,
                "show-in-list": true,
                "name-key": "webmail-url",
                "created-at": "2017-07-27T16:20:43.000Z",
                "updated-at": "2017-07-27T16:20:43.000Z"
              },
              "relationships": {
                "flexible-asset-type": {
                  "data": {
                    "id": "33",
                    "type": "flexible-asset-types"
                  }
                }
              }
            }
          ]
        }

    .PARAMETER FilterEnabled
        Notes: Comma separated values

    .PARAMETER FilterIcon
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'flexible_asset_fields'

        Allowed values:
        'flexible_asset_fields'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'id', 'name', 'created_at', 'updated_at'

        Allowed values:
        'id', '-id', 'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueFlexibleAssetType

        Returns the result of the /flexible_asset_types endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetType -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /flexible_asset_types endpoint

    .EXAMPLE
        Get-ITGlueFlexibleAssetType -AllResults

        Returns every item from the /flexible_asset_types endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueFlexibleAssetType -Id 12345

        Returns the result of the /flexible_asset_types/{id} endpoint

    .NOTES
        Endpoint : GET /flexible_asset_types
        Endpoint : GET /flexible_asset_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Get-ITGlueFlexibleAssetType.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [bool]$FilterEnabled,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterIcon,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [ValidateSet('flexible_asset_fields')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('id', '-id', 'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/flexible_asset_types"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterEnabled' = 'filter[enabled]'; 'FilterIcon' = 'filter[icon]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetTypes\Get-ITGlueFlexibleAssetType.ps1' 481
#Region '.\Public\FlexibleAssetTypes\New-ITGlueFlexibleAssetType.ps1' -1

function New-ITGlueFlexibleAssetType {
<#
    .SYNOPSIS
        Create a flexible asset type

    .DESCRIPTION
        The New-ITGlueFlexibleAssetType cmdlet invokes the POST method of the /flexible_asset_types endpoint (Create a flexible asset type)

        Creates a new flexible asset type in your account. Returns the created object if successful. Use the nested relationships route to add multiple flexible asset fields to a flexible asset type in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible_asset_types",
            "attributes": {
              "name": "Email",
              "description": "Email Platform Information",
              "icon": "envelope",
              "show-in-menu": true
            },
            "relationships": {
              "flexible-asset-fields": {
                "data": [
                  {
                    "type": "flexible_asset_fields",
                    "attributes": {
                      "order": 1,
                      "name": "Domains",
                      "kind": "Tag",
                      "hint": "Tag accepted domains for this email system",
                      "tag-type": "Domains",
                      "required": true,
                      "show-in-list": true
                    }
                  },
                  {
                    "type": "flexible_asset_fields",
                    "attributes": {
                      "order": 2,
                      "name": "Type",
                      "kind": "Select",
                      "hint": "Select the email platform",
                      "default-value": "Office 365\nExchange 2016\nExchange 2013\nGoogle Apps\nPOP/IMAP",
                      "required": true,
                      "use-for-title": true,
                      "show-in-list": true
                    }
                  },
                  {
                    "type": "flexible_asset_fields",
                    "attributes": {
                      "order": 3,
                      "name": "Email Servers",
                      "kind": "Tag",
                      "hint": "Tag server(s) participating in email delivery",
                      "tag-type": "Configurations",
                      "show-in-list": true
                    }
                  },
                  {
                    "type": "flexible_asset_fields",
                    "attributes": {
                      "order": 4,
                      "name": "Location",
                      "kind": "Select",
                      "hint": "Where is the email hosted",
                      "default-value": "Cloud\nOn-Premises"
                    }
                  },
                  {
                    "type": "flexible_asset_fields",
                    "attributes": {
                      "order": 5,
                      "name": "Inbound Delivery",
                      "kind": "Select",
                      "hint": "How is inbound email delivered",
                      "default-value": "Office 365\nGoogle\nProofpoint\nMimecast\nReflexion",
                      "show-in-list": true
                    }
                  },
                  {
                    "type": "flexible_asset_fields",
                    "attributes": {
                      "order": 6,
                      "name": "Webmail URL",
                      "kind": "Text",
                      "show-in-list": true
                    }
                  }
                ]
              }
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_asset_types
        - attributes (object):
          - description (string)
          - enabled (boolean)
          - fields (array) - List of fields for this flexible asset type; each flexible asset type must have at least one field and at least one field with show_in_list set to true
          - icon (string) - icon image name
          - id (integer) - Required identifier for bulk updates
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueFlexibleAssetType -Data @{} -WhatIf

        Shows the POST request to the /flexible_asset_types endpoint without sending it

    .NOTES
        Endpoint : POST /flexible_asset_types

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/New-ITGlueFlexibleAssetType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/flexible_asset_types"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetTypes\New-ITGlueFlexibleAssetType.ps1' 175
#Region '.\Public\FlexibleAssetTypes\Remove-ITGlueFlexibleAssetType.ps1' -1

function Remove-ITGlueFlexibleAssetType {
<#
    .SYNOPSIS
        Delete a flexible asset type

    .DESCRIPTION
        The Remove-ITGlueFlexibleAssetType cmdlet invokes the DELETE method of the /flexible_asset_types/{id} endpoint (Delete a flexible asset type)

        Destroys a single flexible asset type with its ID. Returns a 204 status code if successful.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueFlexibleAssetType -Id 12345 -WhatIf

        Shows the DELETE request to the /flexible_asset_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /flexible_asset_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Remove-ITGlueFlexibleAssetType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetTypes\Remove-ITGlueFlexibleAssetType.ps1' 73
#Region '.\Public\FlexibleAssetTypes\Set-ITGlueFlexibleAssetType.ps1' -1

function Set-ITGlueFlexibleAssetType {
<#
    .SYNOPSIS
        Update a flexible asset type

    .DESCRIPTION
        The Set-ITGlueFlexibleAssetType cmdlet invokes the PATCH method of the /flexible_asset_types/{id} endpoint (Update a flexible asset type)

        Updates the details of an existing flexible asset type in your account. Returns 422 Unprocessable Entity error if any relationships are present in the request.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "flexible_asset_types",
            "attributes": {
              "name": "Email Archive"
              "description": "Archived Email Platform Information",
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - flexible_asset_types
        - attributes (object):
          - description (string)
          - enabled (boolean)
          - fields (array) - List of fields for this flexible asset type; each flexible asset type must have at least one field and at least one field with show_in_list set to true
          - icon (string) - icon image name
          - id (integer) - Required identifier for bulk updates
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueFlexibleAssetType -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /flexible_asset_types/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /flexible_asset_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/FlexibleAssetTypes/Set-ITGlueFlexibleAssetType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/flexible_asset_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\FlexibleAssetTypes\Set-ITGlueFlexibleAssetType.ps1' 110
#Region '.\Public\Groups\Get-ITGlueGroup.ps1' -1

function Get-ITGlueGroup {
<#
    .SYNOPSIS
        List all groups in your account / Retrieve a group

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueGroup cmdlet invokes the GET method of the /groups endpoint (List all groups in your account)

        Returns a list of groups in your account.

        Example return value:

        {
          "data": [
            {
              "id": "42",
              "type": "groups",
              "attributes": {
                "name": "Tech",
                "description": null,
                "my-glue": false,
                "my-glue-account-id": null,
                "hide-from-my-glue": false,
                "auto-add-new-organizations": false,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "43",
              "type": "groups",
              "attributes": {
                "name": "Senior Tech",
                "description": null,
                "my-glue": false,
                "my-glue-account-id": null,
                "hide-from-my-glue": false,
                "auto-add-new-organizations": false,
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueGroup cmdlet invokes the GET method of the /groups/{id} endpoint (Retrieve a group)

        Returns the details of an existing group.

        Example return value:

        {
          "data": {
            "id": "42",
            "type": "groups",
            "attributes": {
              "name": "Tech",
              "description": null,
              "my-glue": false,
              "my-glue-account-id": null,
              "hide-from-my-glue": false,
              "auto-add-new-organizations": false,
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'users', 'organizations', 'resource_type_restrictions', 'my_glue_account'

        Allowed values:
        'users', 'organizations', 'resource_type_restrictions', 'my_glue_account'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueGroup

        Returns the result of the /groups endpoint

    .EXAMPLE
        Get-ITGlueGroup -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /groups endpoint

    .EXAMPLE
        Get-ITGlueGroup -AllResults

        Returns every item from the /groups endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueGroup -Id 12345

        Returns the result of the /groups/{id} endpoint

    .NOTES
        Endpoint : GET /groups
        Endpoint : GET /groups/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/Get-ITGlueGroup.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [ValidateSet('users', 'organizations', 'resource_type_restrictions', 'my_glue_account')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/groups/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/groups"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Groups\Get-ITGlueGroup.ps1' 209
#Region '.\Public\Groups\New-ITGlueGroup.ps1' -1

function New-ITGlueGroup {
<#
    .SYNOPSIS
        Create a group

    .DESCRIPTION
        The New-ITGlueGroup cmdlet invokes the POST method of the /groups endpoint (Create a group)

        Creates a group.

        Sample Payload:

        {
            "data": {
                "type": "groups",
                "attributes": {
                    "name": "my group"
                },
                "relationships": {
                    "my-glue-account": {
                        "data": {
                            "type": "my-glue-account",
                            "attributes": {
                                "id": 1688
                            }
                        }
                    },
                    "users": {
                        "data": [
                            {
                                "type": "users",
                                "attributes": {
                                    "id": 33850
                                }
                            }
                        ]
                    },
                    "organizations": {
                        "data": [
                            {
                                "type": "organizations",
                                "attributes": {
                                    "id": 998356
                                }
                            }
                        ]
                    }
                }
            }
        }
          Response:
        {
            "data": {
                "id": "21217",
                "type": "groups",
                "attributes": {
                    "name": "my group",
                    "created-at": "2025-04-16T15:34:28.000Z",
                    "updated-at": "2025-04-16T15:34:28.000Z",
                    "description": null,
                    "my-glue": true,
                    "my-glue-account-id": 1688,
                    "hide-from-my-glue": false,
                    "auto-add-new-organizations": false
                },
                "relationships": {
                    "my-glue-account": {
                        "data": {
                            "id": "1688",
                            "type": "my_glue_account"
                        }
                    },
                    "organizations": {
                        "data": [
                            {
                                "id": "998356",
                                "type": "organizations"
                            }
                        ]
                    }
                }
            }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - groups
        - attributes (object):
          - accounts_user_ids (array) - Array of account user ids
          - auto_add_new_organizations (boolean) - Automatically add new organizations to this group
          - description (string) - Description of the group
          - hide_from_my_glue (boolean) - Hide this group from my glue
          - id (integer) - Unique identifier for the group bulk update
          - name (string) - Name of the group

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueGroup -Data @{} -WhatIf

        Shows the POST request to the /groups endpoint without sending it

    .NOTES
        Endpoint : POST /groups

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/New-ITGlueGroup.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/groups"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Groups\New-ITGlueGroup.ps1' 163
#Region '.\Public\Groups\Remove-ITGlueGroup.ps1' -1

function Remove-ITGlueGroup {
<#
    .SYNOPSIS
        Delete a group

    .DESCRIPTION
        The Remove-ITGlueGroup cmdlet invokes the DELETE method of the /groups/{id} endpoint (Delete a group)

        Deletes a group.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueGroup -Id 12345 -WhatIf

        Shows the DELETE request to the /groups/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /groups/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/Remove-ITGlueGroup.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/groups/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Groups\Remove-ITGlueGroup.ps1' 73
#Region '.\Public\Groups\Set-ITGlueGroup.ps1' -1

function Set-ITGlueGroup {
<#
    .SYNOPSIS
        Bulk update groups / Update group

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueGroup cmdlet invokes the PATCH method of the /groups endpoint (Bulk update groups)

        Updates a list of groups in bulk. The bulk update PATCH format is similar to the response from a GET on a list resource. It accepts a partial representation of each group-only the attributes you provide will be updated; all others remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "groups",
              "attributes": {
                "id": 1,
                "name": "New Group Name",
                "auto_add_new_organizations": true,
                "accounts_user_ids": [1, 2, 3]
              }
            },
            {
              "type": "groups",
              "attributes": {
                "id": 2,
                "name": "Another Group Name"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueGroup cmdlet invokes the PATCH method of the /groups/{id} endpoint (Update group)

        Updates a group.

        Sample Payload:

        {
          "data": {
            "type": "groups",
            "attributes": {
              "name": "Itglue",
              "accounts_user_ids": [1, 2, 3]
            }
          }
        }
          Response:
        {
            "data": {
                "id": "1",
                "type": "groups",
                "attributes": {
                    "name": "ITGlue",
                    "created-at": "2022-10-06T18:39:51.000Z",
                    "updated-at": "2025-01-17T21:14:45.000Z",
                    "description": "",
                    "my-glue": true,
                    "my-glue-account-id": 1,
                    "hide-from-my-glue": false,
                    "auto-add-new-organizations": false
                },
                "relationships": {}
            }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - groups
        - attributes (object):
          - auto_add_new_organizations (boolean) - Automatically add new organizations to this group
          - description (string) - Description of the group
          - hide_from_my_glue (boolean) - Hide this group from my glue
          - id (integer) - Unique identifier for the group bulk update
          - name (string) - Name of the group

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueGroup -Data @{} -WhatIf

        Shows the PATCH request to the /groups endpoint without sending it

    .EXAMPLE
        Set-ITGlueGroup -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /groups/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /groups
        Endpoint : PATCH /groups/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Groups/Set-ITGlueGroup.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/groups/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/groups"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterName' = 'filter[name]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Groups\Set-ITGlueGroup.ps1' 174
#Region '.\Public\Locations\Get-ITGlueLocation.ps1' -1

function Get-ITGlueLocation {
<#
    .SYNOPSIS
        List all locations in your account / List all locations for a particular organization / Retrieve a location / Retrieve a location for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /locations endpoint (List all locations in your account)

        Returns a list of locations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "795",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "San Francisco - HQ",
                "primary": true,
                "address-1": "120 Kearny Street",
                "address-2": "Unit 508",
                "city": "San Francisco",
                "postal-code": "94108",
                "region-id": 26,
                "region-name": "California",
                "country-id": 84,
                "country-name": "United States",
                "phone": "4152132000",
                "fax": "4152132004",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(415) 213-2000",
                "formatted-fax": "(415) 213-2004"
              }
            },
            {
              "id": "796",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Detroit - Finance",
                "primary": false,
                "address-1": "2014 E Madison Street",
                "address-2": "Ste 400",
                "city": "Detroit",
                "postal-code": "98122",
                "region-id": 102,
                "region-name": "Michigan",
                "country-id": 84,
                "country-name": "United States",
                "phone": "3137182000",
                "fax": "3137182002",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(313) 718-2000",
                "formatted-fax": "(313) 718-2002"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/locations endpoint (List all locations for a particular organization)

        Returns a list of locations for all organizations or for a specified organization.

        Example return value:

        {
          "data": [
            {
              "id": "795",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "San Francisco - HQ",
                "primary": true,
                "address-1": "120 Kearny Street",
                "address-2": "Unit 508",
                "city": "San Francisco",
                "postal-code": "94108",
                "region-id": 26,
                "region-name": "California",
                "country-id": 84,
                "country-name": "United States",
                "phone": "4152132000",
                "fax": "4152132004",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(415) 213-2000",
                "formatted-fax": "(415) 213-2004"
              }
            },
            {
              "id": "796",
              "type": "locations",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "name": "Detroit - Finance",
                "primary": false,
                "address-1": "2014 E Madison Street",
                "address-2": "Ste 400",
                "city": "Detroit",
                "postal-code": "98122",
                "region-id": 102,
                "region-name": "Michigan",
                "country-id": 84,
                "country-name": "United States",
                "phone": "3137182000",
                "fax": "3137182002",
                "notes": null,
                "created-at": "2016-11-08T23:02:06.000Z",
                "updated-at": "2016-11-08T23:02:06.000Z",
                "formatted-phone": "(313) 718-2000",
                "formatted-fax": "(313) 718-2002"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /locations/{id} endpoint (Retrieve a location)

        Returns the details of an existing location.

        Example return value:

        {
          "data": {
            "id": "795",
            "type": "locations",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "San Francisco - HQ",
              "primary": true,
              "address-1": "120 Kearny Street",
              "address-2": "Unit 508",
              "city": "San Francisco",
              "postal-code": "94108",
              "region-id": 26,
              "region-name": "California",
              "country-id": 84,
              "country-name": "United States",
              "phone": "4152132000",
              "fax": "4152132004",
              "notes": null,
              "created-at": "2016-11-08T23:02:06.000Z",
              "updated-at": "2016-11-08T23:02:06.000Z",
              "formatted-phone": "(415) 213-2000",
              "formatted-fax": "(415) 213-2004"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGlueLocation cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/locations/{id} endpoint (Retrieve a location for a particular organization)

        Returns the details of an existing location.

        Example return value:

        {
          "data": {
            "id": "795",
            "type": "locations",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "name": "San Francisco - HQ",
              "primary": true,
              "address-1": "120 Kearny Street",
              "address-2": "Unit 508",
              "city": "San Francisco",
              "postal-code": "94108",
              "region-id": 26,
              "region-name": "California",
              "country-id": 84,
              "country-name": "United States",
              "phone": "4152132000",
              "fax": "4152132004",
              "notes": null,
              "created-at": "2016-11-08T23:02:06.000Z",
              "updated-at": "2016-11-08T23:02:06.000Z",
              "formatted-phone": "(415) 213-2000",
              "formatted-fax": "(415) 213-2004"
            }
          }
        }

    .PARAMETER FilterCity
        Notes: Comma separated values

    .PARAMETER FilterCountryId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRegionId
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'adapters_resources', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'primary', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'primary', '-primary', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueLocation

        Returns the result of the /locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -AllResults

        Returns every item from the /locations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/locations endpoint

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/locations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueLocation -Id 12345

        Returns the result of the /locations/{id} endpoint

    .EXAMPLE
        Get-ITGlueLocation -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/locations/{id} endpoint

    .NOTES
        Endpoint : GET /locations
        Endpoint : GET /organizations/{organization_id}/relationships/locations
        Endpoint : GET /locations/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/locations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/Get-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterCity,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterRegionId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('adapters_resources', 'attachments', 'passwords', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'id', '-id', 'primary', '-primary', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id'
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Locations\Get-ITGlueLocation.ps1' 442
#Region '.\Public\Locations\New-ITGlueLocation.ps1' -1

function New-ITGlueLocation {
<#
    .SYNOPSIS
        Create a location / Create a location for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueLocation cmdlet invokes the POST method of the /locations endpoint (Create a location)

        Creates a new location under the specified organization. The :organization_id is specified in the URL or in the request body for '/locations' route. Returns a 201 status on success; the created object is returned the response body.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "organization_id": 1,
              "name": "Main",
              "address_1": "1550 Bryant St",
              "address_2": "7th Floor",
              "City": "San Francisco",
              "postal_code": "94103",
              "region_id": 26,
              "country_id": 84
            }
          }
        }

        Use the nested relationships route to add multiple locations to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                "name": "Main",
                "address_1": "1550 Bryant St",
                "address_2": "7th Floor",
                "City": "San Francisco",
                "postal_code": "94103",
                "region_id": 26,
                "country_id": 84
              }
            },
            {
              "type": "locations",
              "attributes": {
                "name": "IBM Nederland BV",
                "address_1": "Johan Huizingalaan 765",
                "address_2": null,
                "City": "Amsterdam",
                "postal_code": "1066 VH",
                "phone": "310205145452"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGlueLocation cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/locations endpoint (Create a location for a particular organization)

        Creates a new location under the specified organization. The :organization_id is specified in the URL or in the request body for '/locations' route. Returns a 201 status on success; the created object is returned the response body.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "organization_id": 1,
              "name": "Main",
              "address_1": "1550 Bryant St",
              "address_2": "7th Floor",
              "City": "San Francisco",
              "postal_code": "94103",
              "region_id": 26,
              "country_id": 84
            }
          }
        }

        Use the nested relationships route to add multiple locations to an organization in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                "name": "Main",
                "address_1": "1550 Bryant St",
                "address_2": "7th Floor",
                "City": "San Francisco",
                "postal_code": "94103",
                "region_id": 26,
                "country_id": 84
              }
            },
            {
              "type": "locations",
              "attributes": {
                "name": "IBM Nederland BV",
                "address_1": "Johan Huizingalaan 765",
                "address_2": null,
                "City": "Amsterdam",
                "postal_code": "1066 VH",
                "phone": "310205145452"
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - locations
        - attributes (object):
          - address_1 (string)
          - address_2 (string)
          - city (string)
          - country_id (integer)
          - fax (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - phone (string)
          - postal_code (string)
          - primary (boolean)
          - region_id (integer)
          - restricted (boolean)

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueLocation -Data @{} -WhatIf

        Shows the POST request to the /locations endpoint without sending it

    .EXAMPLE
        New-ITGlueLocation -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/locations endpoint without sending it

    .NOTES
        Endpoint : POST /locations
        Endpoint : POST /organizations/{organization_id}/relationships/locations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/New-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Locations\New-ITGlueLocation.ps1' 227
#Region '.\Public\Locations\Remove-ITGlueLocation.ps1' -1

function Remove-ITGlueLocation {
<#
    .SYNOPSIS
        Delete multiple locations / Delete multiple locations for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGlueLocation cmdlet invokes the DELETE method of the /locations endpoint (Delete multiple locations)

        Deletes one or more specified locations. Returns the deleted locations and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "locations",
              "attributes": {
                 "id": 4
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Remove-ITGlueLocation cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/locations/{id} endpoint (Delete multiple locations for a particular organization)

        Deletes one or more specified locations. Returns the deleted locations and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "locations",
              "attributes": {
                 "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - locations
        - attributes (object):
          - id (integer)

    .PARAMETER FilterCity
        Notes: Comma separated values

    .PARAMETER FilterCountryId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRegionId
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueLocation -Data @{} -WhatIf

        Shows the DELETE request to the /locations endpoint without sending it

    .EXAMPLE
        Remove-ITGlueLocation -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/locations/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /locations
        Endpoint : DELETE /organizations/{organization_id}/relationships/locations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/Remove-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterCity,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterRegionId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data' -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Locations\Remove-ITGlueLocation.ps1' 221
#Region '.\Public\Locations\Set-ITGlueLocation.ps1' -1

function Set-ITGlueLocation {
<#
    .SYNOPSIS
        Update multiple locations / Update a location / Update a location for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueLocation cmdlet invokes the PATCH method of the /locations endpoint (Update multiple locations)

        Updates a list of locations, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "locations",
              "attributes": {
                "id": 795,
                "name": "San Francisco - Main"
              }
            },
            {
              "type": "locations",
              "attributes": {
                "id": 796,
                "name": "North Detroit - Finance"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueLocation cmdlet invokes the PATCH method of the /locations/{id} endpoint (Update a location)

        Updates the details of an existing location. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "name": "Downtown San Francisco"
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGlueLocation cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/locations/{id} endpoint (Update a location for a particular organization)

        Updates the details of an existing location. Returns 422 Bad Request error if trying to update an externally synced record.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "locations",
            "attributes": {
              "name": "Downtown San Francisco"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - locations
        - attributes (object):
          - address_1 (string)
          - address_2 (string)
          - city (string)
          - country_id (integer)
          - fax (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - phone (string)
          - postal_code (string)
          - primary (boolean)
          - region_id (integer)
          - restricted (boolean)

    .PARAMETER FilterCity
        Notes: Comma separated values

    .PARAMETER FilterCountryId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRegionId
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route.

        Notes: Must be a valid organization ID in your account.

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueLocation -Data @{} -WhatIf

        Shows the PATCH request to the /locations endpoint without sending it

    .EXAMPLE
        Set-ITGlueLocation -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /locations/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueLocation -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/locations/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /locations
        Endpoint : PATCH /locations/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/locations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Locations/Set-ITGlueLocation.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterCity,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterRegionId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/locations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/locations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCity' = 'filter[city]'; 'FilterCountryId' = 'filter[country_id]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRegionId' = 'filter[region_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Locations\Set-ITGlueLocation.ps1' 254
#Region '.\Public\Logs\Get-ITGlueLog.ps1' -1

function Get-ITGlueLog {
<#
    .SYNOPSIS
        Get the activity logs for most recent 30 days

    .DESCRIPTION
        The Get-ITGlueLog cmdlet invokes the GET method of the /logs endpoint (Get the activity logs for most recent 30 days)

        Get all activity logs of the account for most recent 30 days.

        **IMPORTANT NOTE:** This endpoint is limited to **5** pages of results. If more results are desired, setting a larger page [size] will increase the number of results per page. To iterate over even more results, use filter [created_at] (with created_at sort) to fetch a subset of results based on timestamp, then use the last timestamp in the last page the start date in the filter for the next request.

        Example return value:

        {
          "data":[
            {
              "id": "574989297464115201",
              "type": "logs",
              "attributes":{
                "created-at": "2021-07-24T00:55:31.000Z",
                "level": 2,
                "account-id": 1,
                "user-id": 1,
                "organization-id": 1,
                "action": "create",
                "resource-type": "User",
                "resource-name": "Super Admin",
                "ip-address": "10.21.0.10",
                "ip-city": "San Diego",
                "ip-region": "CA",
                "ip-country": "United States",
                "user-agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.164 Safari/537.36"
              }
            }
          ]
        }

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER PageNumber
        Notes: Must be a value between 1 and 5 (inclusive).

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'created_at'

        Allowed values:
        'created_at', '-created_at'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueLog

        Returns the result of the /logs endpoint

    .EXAMPLE
        Get-ITGlueLog -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /logs endpoint

    .EXAMPLE
        Get-ITGlueLog -AllResults

        Returns every item from the /logs endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /logs

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Logs/Get-ITGlueLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 5)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false)]
        [ValidateSet('created_at', '-created_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/logs"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Logs\Get-ITGlueLog.ps1' 148
#Region '.\Public\Manufacturers\Get-ITGlueManufacturer.ps1' -1

function Get-ITGlueManufacturer {
<#
    .SYNOPSIS
        List all manufacturers / Retrieve a manufacturer

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueManufacturer cmdlet invokes the GET method of the /manufacturers endpoint (List all manufacturers)

        Returns a list of the manufacturer names in your account.

        Example return value:

        {
          "data": [
            {
              "id": "494",
              "type": "manufacturers",
              "attributes": {
                "name": "Meraki",
                "created-at": "2016-11-01T17:55:45.000Z",
                "updated-at": "2016-11-01T17:55:45.000Z"
              }
            },
            {
              "id": "495",
              "type": "manufacturers",
              "attributes": {
                "name": "Apple",
                "created-at": "2016-11-01T17:55:45.000Z",
                "updated-at": "2016-11-01T17:55:45.000Z"
              }
            },
            {
              "id": "496",
              "type": "manufacturers",
              "attributes": {
                "name": "Cisco",
                "created-at": "2016-11-01T17:55:45.000Z",
                "updated-at": "2016-11-01T17:55:45.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueManufacturer cmdlet invokes the GET method of the /manufacturers/{id} endpoint (Retrieve a manufacturer)

        Returns the details of an existing manufacturer name.

        Example return value:

        {
          "data": {
            "id": "494",
            "type": "manufacturers",
            "attributes": {
              "name": "Meraki",
              "created-at": "2016-11-01T17:55:45.000Z",
              "updated-at": "2016-11-01T17:55:45.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueManufacturer

        Returns the result of the /manufacturers endpoint

    .EXAMPLE
        Get-ITGlueManufacturer -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /manufacturers endpoint

    .EXAMPLE
        Get-ITGlueManufacturer -AllResults

        Returns every item from the /manufacturers endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueManufacturer -Id 12345

        Returns the result of the /manufacturers/{id} endpoint

    .NOTES
        Endpoint : GET /manufacturers
        Endpoint : GET /manufacturers/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Manufacturers/Get-ITGlueManufacturer.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/manufacturers"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Manufacturers\Get-ITGlueManufacturer.ps1' 192
#Region '.\Public\Manufacturers\New-ITGlueManufacturer.ps1' -1

function New-ITGlueManufacturer {
<#
    .SYNOPSIS
        Create a new manufacturer

    .DESCRIPTION
        The New-ITGlueManufacturer cmdlet invokes the POST method of the /manufacturers endpoint (Create a new manufacturer)

        Creates a new manufacturer name. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "manufacturers",
            "attributes": {
              "name": "Meraki"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - manufacturers
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueManufacturer -Data @{} -WhatIf

        Shows the POST request to the /manufacturers endpoint without sending it

    .NOTES
        Endpoint : POST /manufacturers

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Manufacturers/New-ITGlueManufacturer.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/manufacturers"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Manufacturers\New-ITGlueManufacturer.ps1' 95
#Region '.\Public\Manufacturers\Set-ITGlueManufacturer.ps1' -1

function Set-ITGlueManufacturer {
<#
    .SYNOPSIS
        Update a manufacturer

    .DESCRIPTION
        The Set-ITGlueManufacturer cmdlet invokes the PATCH method of the /manufacturers/{id} endpoint (Update a manufacturer)

        Updates an existing manufacturer name. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "manufacturers",
            "attributes": {
              "name": "Meraki"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - manufacturers
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueManufacturer -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /manufacturers/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /manufacturers/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Manufacturers/Set-ITGlueManufacturer.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Manufacturers\Set-ITGlueManufacturer.ps1' 102
#Region '.\Public\Models\Get-ITGlueModel.ps1' -1

function Get-ITGlueModel {
<#
    .SYNOPSIS
        List all models in your account / List all models for a particular manufacturer / Retrieve a model / Retrieve a model for a particular manufacturer

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueModel cmdlet invokes the GET method of the /models endpoint (List all models in your account)

        Returns a list of model names for all manufacturers or for a specified manufacturer.

        Example return value:

         {
           "data": [
            {
               "id": "1",
               "type": "models",
               "attributes": {
                 "name": "MX64",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "2",
               "type": "models",
               "attributes": {
                 "name": "MX80",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "3",
               "type": "models",
               "attributes": {
                 "name": "MX42",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ByManufacturer ] - The Get-ITGlueModel cmdlet invokes the GET method of the /manufacturers/{manufacturer_id}/relationships/models endpoint (List all models for a particular manufacturer)

        Returns a list of model names for all manufacturers or for a specified manufacturer.

        Example return value:

         {
           "data": [
            {
               "id": "1",
               "type": "models",
               "attributes": {
                 "name": "MX64",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "2",
               "type": "models",
               "attributes": {
                 "name": "MX80",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
               "id": "3",
               "type": "models",
               "attributes": {
                 "name": "MX42",
                 "created-at": "2016-09-14T17:02:44.000Z",
                 "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueModel cmdlet invokes the GET method of the /models/{id} endpoint (Retrieve a model)

        Returns the details of an existing model name.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "models",
            "attributes": {
              "name": "MX80",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

        Parameter set [ ByManufacturerById ] - The Get-ITGlueModel cmdlet invokes the GET method of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint (Retrieve a model for a particular manufacturer)

        Returns the details of an existing model name.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "models",
            "attributes": {
              "name": "MX80",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'id', 'name', 'manufacturer_id', 'created_at', 'updated_at'

        Allowed values:
        'id', '-id', 'name', '-name', 'manufacturer_id', '-manufacturer_id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER ManufacturerId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueModel

        Returns the result of the /models endpoint

    .EXAMPLE
        Get-ITGlueModel -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /models endpoint

    .EXAMPLE
        Get-ITGlueModel -AllResults

        Returns every item from the /models endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345

        Returns the result of the /manufacturers/{manufacturer_id}/relationships/models endpoint

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /manufacturers/{manufacturer_id}/relationships/models endpoint

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345 -AllResults

        Returns every item from the /manufacturers/{manufacturer_id}/relationships/models endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueModel -Id 12345

        Returns the result of the /models/{id} endpoint

    .EXAMPLE
        Get-ITGlueModel -ManufacturerId 12345 -Id 12345

        Returns the result of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint

    .NOTES
        Endpoint : GET /models
        Endpoint : GET /manufacturers/{manufacturer_id}/relationships/models
        Endpoint : GET /models/{id}
        Endpoint : GET /manufacturers/{manufacturer_id}/relationships/models/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Models/Get-ITGlueModel.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturer')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturerById')]
        [Alias('manufacturer_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ManufacturerId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByManufacturerById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [ValidateSet('id', '-id', 'name', '-name', 'manufacturer_id', '-manufacturer_id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByManufacturer')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByManufacturer' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId' -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByManufacturerById' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId', 'Id'
            }
            default {
                $ResourceUri = "/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterId' = 'filter[id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Models\Get-ITGlueModel.ps1' 292
#Region '.\Public\Models\New-ITGlueModel.ps1' -1

function New-ITGlueModel {
<#
    .SYNOPSIS
        Create a model / Create a model for a particular manufacturer

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGlueModel cmdlet invokes the POST method of the /models endpoint (Create a model)

        Creates a model name under the manufacturer specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple models to a manufacturer in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "models",
            "attributes": {
              "name": "MX80",
              "manufacturer-id": 494
            }
          }
        }

        Parameter set [ ByManufacturer ] - The New-ITGlueModel cmdlet invokes the POST method of the /manufacturers/{manufacturer_id}/relationships/models endpoint (Create a model for a particular manufacturer)

        Creates a model name under the manufacturer specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple models to a manufacturer in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "models",
            "attributes": {
              "name": "MX80",
              "manufacturer-id": 494
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - models
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - manufacturer_id (integer) - Not required when using nested relationship routes
          - name (string)

    .PARAMETER ManufacturerId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueModel -Data @{} -WhatIf

        Shows the POST request to the /models endpoint without sending it

    .EXAMPLE
        New-ITGlueModel -ManufacturerId 12345 -Data @{} -WhatIf

        Shows the POST request to the /manufacturers/{manufacturer_id}/relationships/models endpoint without sending it

    .NOTES
        Endpoint : POST /models
        Endpoint : POST /manufacturers/{manufacturer_id}/relationships/models

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Models/New-ITGlueModel.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturer')]
        [Alias('manufacturer_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ManufacturerId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByManufacturer')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByManufacturer' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Models\New-ITGlueModel.ps1' 138
#Region '.\Public\Models\Set-ITGlueModel.ps1' -1

function Set-ITGlueModel {
<#
    .SYNOPSIS
        Update multiple models / Update a model / Update a model for a particular manufacturer

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueModel cmdlet invokes the PATCH method of the /models endpoint (Update multiple models)

        Updates a list of model names, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "models",
              "attributes": {
                "id": 1,
                "name": "MX64",
                "manufacturer-id": 494
              }
            },
            {
              "type": "models",
              "attributes": {
                "id": 2,
                "name": "MX80",
                "manufacturer-id": 494
              }
            },
            {
              "type": "models",
              "attributes": {
                "id": 3,
                "name": "MX42",
                "manufacturer-id": 494
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueModel cmdlet invokes the PATCH method of the /models/{id} endpoint (Update a model)

        Updates an existing model name. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "models",
            "attributes": {
              "name": "MX80",
              "manufacturer-id": 494
            }
          }
        }

        Parameter set [ ByManufacturerById ] - The Set-ITGlueModel cmdlet invokes the PATCH method of the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint (Update a model for a particular manufacturer)

        Updates an existing model name. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "models",
            "attributes": {
              "name": "MX80",
              "manufacturer-id": 494
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - models
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - manufacturer_id (integer) - Not required when using nested relationship routes
          - name (string)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ManufacturerId
        Only required for nested relationships route

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueModel -Data @{} -WhatIf

        Shows the PATCH request to the /models endpoint without sending it

    .EXAMPLE
        Set-ITGlueModel -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /models/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGlueModel -ManufacturerId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /manufacturers/{manufacturer_id}/relationships/models/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /models
        Endpoint : PATCH /models/{id}
        Endpoint : PATCH /manufacturers/{manufacturer_id}/relationships/models/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Models/Set-ITGlueModel.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByManufacturerById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByManufacturerById')]
        [Alias('manufacturer_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ManufacturerId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByManufacturerById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByManufacturerById' {
                $ResourceUri = "/manufacturers/$([System.Uri]::EscapeDataString($ManufacturerId))/relationships/models/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ManufacturerId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/models"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Models\Set-ITGlueModel.ps1' 199
#Region '.\Public\OperatingSystems\Get-ITGlueOperatingSystem.ps1' -1

function Get-ITGlueOperatingSystem {
<#
    .SYNOPSIS
        List all operating systems / Retrieve an operating system

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueOperatingSystem cmdlet invokes the GET method of the /operating_systems endpoint (List all operating systems)

        Returns a list of supported operating systems.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "operating-systems",
              "attributes": {
                "name": "Mac OS X 10.0 Cheetah",
                "platform-id": 1,
                "platform-name": "Mac OS",
                "created-at": "2016-10-12T21:15:00.000Z",
                "updated-at": "2016-10-12T21:15:00.000Z"
              }
            },
            {
              "id": "2",
              "type": "operating-systems",
              "attributes": {
                "name": "Mac OS X 10.1 Puma",
                "platform-id": 1,
                "platform-name": "Mac OS",
                "created-at": "2016-10-12T21:15:00.000Z",
                "updated-at": "2016-10-12T21:15:00.000Z"
              }
            },
            {
              "id": "3",
              "type": "operating-systems",
              "attributes": {
                "name": "Mac OS X 10.2 Jaguar",
                "platform-id": 1,
                "platform-name": "Mac OS",
                "created-at": "2016-10-12T21:15:00.000Z",
                "updated-at": "2016-10-12T21:15:00.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueOperatingSystem cmdlet invokes the GET method of the /operating_systems/{id} endpoint (Retrieve an operating system)

        Returns the details of one of the supported operating systems.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "operating-systems",
            "attributes": {
              "name": "Mac OS X 10.0 Cheetah",
              "platform-id": 1,
              "platform-name": "Mac OS",
              "created-at": "2016-10-12T21:15:00.000Z",
              "updated-at": "2016-10-12T21:15:00.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueOperatingSystem

        Returns the result of the /operating_systems endpoint

    .EXAMPLE
        Get-ITGlueOperatingSystem -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /operating_systems endpoint

    .EXAMPLE
        Get-ITGlueOperatingSystem -AllResults

        Returns every item from the /operating_systems endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueOperatingSystem -Id 12345

        Returns the result of the /operating_systems/{id} endpoint

    .NOTES
        Endpoint : GET /operating_systems
        Endpoint : GET /operating_systems/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OperatingSystems/Get-ITGlueOperatingSystem.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/operating_systems/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/operating_systems"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\OperatingSystems\Get-ITGlueOperatingSystem.ps1' 200
#Region '.\Public\Organizations\Get-ITGlueOrganization.ps1' -1

function Get-ITGlueOrganization {
<#
    .SYNOPSIS
        List all organizations in your account / Retrieve an organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueOrganization cmdlet invokes the GET method of the /organizations endpoint (List all organizations in your account)

        Returns a list of organizations in your account.

        Any quick notes on an organization will be truncated to the first 250 characters. The full quick notes are available via the Show request.

        Example return value:

        {
          "data": [
            {
              "id": "2",
              "type": "organizations",
              "attributes": {
                "name": "Happy Frog",
                "alert": null,
                "description": null,
                "organization-type-id": 86,
                "organization-type-name": "Customer",
                "organization-status-id": 68,
                "organization-status-name": "Active",
                "primary": false,
                "logo": "",
                "quick-notes": null,
                "short-name": "happy",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z",
                "parent-id": "1",
                "ancestor-ids": "[1,6]"
              }
            },
            {
              "id": "6",
              "type": "organizations",
              "attributes": {
                "name": "Kraken Techs",
                "alert": null,
                "description": null,
                "organization-type-id": 15,
                "organization-type-name": "Owner",
                "organization-status-id": 68,
                "organization-status-name": "Active",
                "primary": true,
                "logo": "",
                "quick-notes": null,
                "short-name": "kraken",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z",
                "parent-id": "1",
                "ancestor-ids": "[1,6]"
              }
            },
            {
              "id": "9",
              "type": "organizations",
              "attributes": {
                "name": "Dell Support",
                "alert": null,
                "description": null,
                "organization-type-id": 87,
                "organization-type-name": "Vendor",
                "organization-status-id": 68,
                "organization-status-name": "Active",
                "primary": false,
                "logo": "",
                "quick-notes": null,
                "short-name": "dell",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z",
                "parent-id": "1",
                "ancestor-ids": "[1,6]"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueOrganization cmdlet invokes the GET method of the /organizations/{id} endpoint (Retrieve an organization)

        Returns the details of an existing organization.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "organizations",
            "attributes": {
              "name": "Happy Frog",
              "alert": null,
              "description": null,
              "organization-type-id": 86,
              "organization-type-name": "Customer",
              "organization-status-id": 68,
              "organization-status-name": "Active",
              "primary": false,
              "logo": "",
              "quick-notes": null,
              "short-name": "happy",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z",
              "parent-id": "1",
              "ancestor-ids": "[1,6]"
            }
          }
        }

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterExcludeId
        Notes: Comma separated values

    .PARAMETER FilterExcludeName
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterGroupId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMyGlueAccountId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterPrimary
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterRangeMyGlueAccountId
        Notes: Comma separated values

        To filter on a specific range, supply two comma-separated values (e.g. "2, 10" is filtering for all that are greater than or equal to 2 and less than or equal to 10). Or, an asterisk ( * ) can filter on values either greater than or equal to (e.g. "2, *"), or less than or equal to ("*, 10")

    .PARAMETER FilterUpdatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'adapters_resources', 'attachments', 'rmm_companies'

        Allowed values:
        'adapters_resources', 'attachments', 'rmm_companies'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'updated_at', 'organization_status_name', 'organization_type_name', 'created_at', 'short_name', 'my_glue_account_id'

        Allowed values:
        'name', '-name', 'id', '-id', 'updated_at', '-updated_at', 'organization_status_name', '-organization_status_name', 'organization_type_name', '-organization_type_name', 'created_at', '-created_at', 'short_name', '-short_name', 'my_glue_account_id', '-my_glue_account_id'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueOrganization

        Returns the result of the /organizations endpoint

    .EXAMPLE
        Get-ITGlueOrganization -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations endpoint

    .EXAMPLE
        Get-ITGlueOrganization -AllResults

        Returns every item from the /organizations endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueOrganization -Id 12345

        Returns the result of the /organizations/{id} endpoint

    .NOTES
        Endpoint : GET /organizations
        Endpoint : GET /organizations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/Get-ITGlueOrganization.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterExcludeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterExcludeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterExcludeOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterExcludeOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterGroupId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterMyGlueAccountId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterPrimary,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterRangeMyGlueAccountId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterUpdatedAt,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [ValidateSet('adapters_resources', 'attachments', 'rmm_companies')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'updated_at', '-updated_at', 'organization_status_name', '-organization_status_name', 'organization_type_name', '-organization_type_name', 'created_at', '-created_at', 'short_name', '-short_name', 'my_glue_account_id', '-my_glue_account_id')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/organizations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'FilterExcludeId' = 'filter[exclude][id]'; 'FilterExcludeName' = 'filter[exclude][name]'; 'FilterExcludeOrganizationStatusId' = 'filter[exclude][organization_status_id]'; 'FilterExcludeOrganizationTypeId' = 'filter[exclude][organization_type_id]'; 'FilterGroupId' = 'filter[group_id]'; 'FilterId' = 'filter[id]'; 'FilterMyGlueAccountId' = 'filter[my_glue_account_id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationStatusId' = 'filter[organization_status_id]'; 'FilterOrganizationTypeId' = 'filter[organization_type_id]'; 'FilterPrimary' = 'filter[primary]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterRangeMyGlueAccountId' = 'filter[range][my_glue_account_id]'; 'FilterUpdatedAt' = 'filter[updated_at]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Organizations\Get-ITGlueOrganization.ps1' 355
#Region '.\Public\Organizations\New-ITGlueOrganization.ps1' -1

function New-ITGlueOrganization {
<#
    .SYNOPSIS
        Create an organization

    .DESCRIPTION
        The New-ITGlueOrganization cmdlet invokes the POST method of the /organizations endpoint (Create an organization)

        Creates an organization. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organizations",
            "attributes": {
              "name": "Accent Fit",
              "description": "To be added by Ken in Sales",
              "organization-type-id": 86,
              "organization-status-id": 68,
              "quick-notes": "Onboarding started week of August 17"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organizations
        - attributes (object):
          - alert (string)
          - description (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_status_id (integer)
          - organization_type_id (integer)
          - parent_id (integer)
          - quick_notes (string)
          - short_name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueOrganization -Data @{} -WhatIf

        Shows the POST request to the /organizations endpoint without sending it

    .NOTES
        Endpoint : POST /organizations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/New-ITGlueOrganization.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organizations"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Organizations\New-ITGlueOrganization.ps1' 107
#Region '.\Public\Organizations\Remove-ITGlueOrganization.ps1' -1

function Remove-ITGlueOrganization {
<#
    .SYNOPSIS
        Delete multiple organizations

    .DESCRIPTION
        The Remove-ITGlueOrganization cmdlet invokes the DELETE method of the /organizations endpoint (Delete multiple organizations)

        Marks organizations identified by the specified organization IDs for deletion. Because it can be a long procedure to delete organizations, removal from the system may not happen immediately.

        If everything is OK, the server will return a 200 status code and the objects that will be deleted. If an organization can't be deleted or doesn't exist, an error will be returned instead.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "organizations",
              "attributes": {
                "id": 5
              }
            },
            {
              "type": "organizations",
              "attributes": {
                "id": 24
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organizations
        - attributes (object):
          - id (integer)

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterExcludeId
        Notes: Comma separated values

    .PARAMETER FilterExcludeName
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterGroupId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMyGlueAccountId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterPrimary
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterUpdatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganization -Data @{} -WhatIf

        Shows the DELETE request to the /organizations endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/Remove-ITGlueOrganization.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false)]
        [int64]$FilterExcludeId,

        [Parameter(Mandatory = $false)]
        [string]$FilterExcludeName,

        [Parameter(Mandatory = $false)]
        [int64]$FilterExcludeOrganizationStatusId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterExcludeOrganizationTypeId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterGroupId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterMyGlueAccountId,

        [Parameter(Mandatory = $false)]
        [string]$FilterName,

        [Parameter(Mandatory = $false)]
        [int64]$FilterOrganizationStatusId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterOrganizationTypeId,

        [Parameter(Mandatory = $false)]
        [string]$FilterPrimary,

        [Parameter(Mandatory = $false)]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false)]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false)]
        [string]$FilterUpdatedAt,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organizations"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'FilterExcludeId' = 'filter[exclude][id]'; 'FilterExcludeName' = 'filter[exclude][name]'; 'FilterExcludeOrganizationStatusId' = 'filter[exclude][organization_status_id]'; 'FilterExcludeOrganizationTypeId' = 'filter[exclude][organization_type_id]'; 'FilterGroupId' = 'filter[group_id]'; 'FilterId' = 'filter[id]'; 'FilterMyGlueAccountId' = 'filter[my_glue_account_id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationStatusId' = 'filter[organization_status_id]'; 'FilterOrganizationTypeId' = 'filter[organization_type_id]'; 'FilterPrimary' = 'filter[primary]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterUpdatedAt' = 'filter[updated_at]' }
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Organizations\Remove-ITGlueOrganization.ps1' 205
#Region '.\Public\Organizations\Set-ITGlueOrganization.ps1' -1

function Set-ITGlueOrganization {
<#
    .SYNOPSIS
        Update multiple organizations / Update an organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueOrganization cmdlet invokes the PATCH method of the /organizations endpoint (Update multiple organizations)

        Updates a list of organizations, also known as bulk updating. Bulk updates using a nested relationships route are not supported. Returns 422 Bad Request error if trying to update an externally synced record on attributes other than: alert, description, quick_notes, my_glue_account_id

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "organizations",
              "attributes": {
                "id": 28,
                "organization-status-id": 70
              }
            },
            {
              "type": "organizations",
              "attributes": {
                "id": 29,
                "organization-status-id": 70
              }
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGlueOrganization cmdlet invokes the PATCH method of the /organizations/{id} endpoint (Update an organization)

        Updates the details of an existing organization. Returns 422 Bad Request error if trying to update an externally synced record on attributes other than: alert, description, quick_notes, my_glue_account_id

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organizations",
            "attributes": {
              "organization-type-id": 86,
              "organization-status-id": 68,
              "quick-notes": "Onboarding completed week of September 12",
              "short-name": "accfit"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organizations
        - attributes (object):
          - alert (string)
          - description (string)
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_status_id (integer)
          - organization_type_id (integer)
          - parent_id (integer)
          - quick_notes (string)
          - short_name (string)

    .PARAMETER FilterCreatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterExcludeId
        Notes: Comma separated values

    .PARAMETER FilterExcludeName
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterExcludeOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterGroupId
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterMyGlueAccountId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationStatusId
        Notes: Comma separated values

    .PARAMETER FilterOrganizationTypeId
        Notes: Comma separated values

    .PARAMETER FilterPrimary
        Notes: Comma separated values

    .PARAMETER FilterPsaId
        Notes: This must be accompanied by the filter for psa_integration_type

        Notes: Comma separated values

    .PARAMETER FilterPsaIntegrationType
        Notes: Comma separated values

        Allowed values:
        'manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex'

    .PARAMETER FilterUpdatedAt
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueOrganization -Data @{} -WhatIf

        Shows the PATCH request to the /organizations endpoint without sending it

    .EXAMPLE
        Set-ITGlueOrganization -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /organizations
        Endpoint : PATCH /organizations/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Organizations/Set-ITGlueOrganization.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterCreatedAt,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterExcludeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterExcludeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterExcludeOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterExcludeOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterGroupId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterMyGlueAccountId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationStatusId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterOrganizationTypeId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPrimary,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterPsaId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [ValidateSet('manage', 'autotask', 'tigerpaw', 'kaseya-bms', 'pulseway-psa', 'vorex')]
        [string]$FilterPsaIntegrationType,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [string]$FilterUpdatedAt,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/organizations"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterCreatedAt' = 'filter[created_at]'; 'FilterExcludeId' = 'filter[exclude][id]'; 'FilterExcludeName' = 'filter[exclude][name]'; 'FilterExcludeOrganizationStatusId' = 'filter[exclude][organization_status_id]'; 'FilterExcludeOrganizationTypeId' = 'filter[exclude][organization_type_id]'; 'FilterGroupId' = 'filter[group_id]'; 'FilterId' = 'filter[id]'; 'FilterMyGlueAccountId' = 'filter[my_glue_account_id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationStatusId' = 'filter[organization_status_id]'; 'FilterOrganizationTypeId' = 'filter[organization_type_id]'; 'FilterPrimary' = 'filter[primary]'; 'FilterPsaId' = 'filter[psa_id]'; 'FilterPsaIntegrationType' = 'filter[psa_integration_type]'; 'FilterUpdatedAt' = 'filter[updated_at]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Organizations\Set-ITGlueOrganization.ps1' 258
#Region '.\Public\OrganizationStatuses\Get-ITGlueOrganizationStatus.ps1' -1

function Get-ITGlueOrganizationStatus {
<#
    .SYNOPSIS
        List all organization statuses / Retrieve an organization status

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueOrganizationStatus cmdlet invokes the GET method of the /organization_statuses endpoint (List all organization statuses)

        Returns a list of the organization statuses in your account.

        Example return value:

        {
          "data": [
            {
              "id": "68",
              "type": "organization-statuses",
              "attributes": {
                "name": "Active",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "69",
              "type": "organization-statuses",
              "attributes": {
                "name": "Inactive",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "70",
              "type": "organization-statuses",
              "attributes": {
                "name": "Testing Only",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueOrganizationStatus cmdlet invokes the GET method of the /organization_statuses/{id} endpoint (Retrieve an organization status)

        Returns the details of an existing organization status.

        Example return value:

        {
          "data": {
            "id": "68",
            "type": "organization-statuses",
            "attributes": {
              "name": "Active",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueOrganizationStatus

        Returns the result of the /organization_statuses endpoint

    .EXAMPLE
        Get-ITGlueOrganizationStatus -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organization_statuses endpoint

    .EXAMPLE
        Get-ITGlueOrganizationStatus -AllResults

        Returns every item from the /organization_statuses endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueOrganizationStatus -Id 12345

        Returns the result of the /organization_statuses/{id} endpoint

    .NOTES
        Endpoint : GET /organization_statuses
        Endpoint : GET /organization_statuses/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationStatuses/Get-ITGlueOrganizationStatus.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/organization_statuses/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/organization_statuses"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\OrganizationStatuses\Get-ITGlueOrganizationStatus.ps1' 192
#Region '.\Public\OrganizationStatuses\New-ITGlueOrganizationStatus.ps1' -1

function New-ITGlueOrganizationStatus {
<#
    .SYNOPSIS
        Create an organization status

    .DESCRIPTION
        The New-ITGlueOrganizationStatus cmdlet invokes the POST method of the /organization_statuses endpoint (Create an organization status)

        Creates a new organization status in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organization-statuses",
            "attributes": {
              "name": "Active"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organization_statuses
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueOrganizationStatus -Data @{} -WhatIf

        Shows the POST request to the /organization_statuses endpoint without sending it

    .NOTES
        Endpoint : POST /organization_statuses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationStatuses/New-ITGlueOrganizationStatus.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organization_statuses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\OrganizationStatuses\New-ITGlueOrganizationStatus.ps1' 95
#Region '.\Public\OrganizationStatuses\Remove-ITGlueOrganizationStatus.ps1' -1

function Remove-ITGlueOrganizationStatus {
<#
    .SYNOPSIS
        Delete the given organization status

    .DESCRIPTION
        The Remove-ITGlueOrganizationStatus cmdlet invokes the DELETE method of the /organization_statuses/{id} endpoint (Delete the given organization status)

        Delete the given organization status. Returns 204 if successful. Statuses actively synced with an adapter cannot be deleted (423). Statuses like ('Active', 'Inactive') cannot be deleted. Statuses referenced by one or more organizations cannot be deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganizationStatus -Id 12345 -WhatIf

        Shows the DELETE request to the /organization_statuses/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /organization_statuses/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationStatuses/Remove-ITGlueOrganizationStatus.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/organization_statuses/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\OrganizationStatuses\Remove-ITGlueOrganizationStatus.ps1' 73
#Region '.\Public\OrganizationStatuses\Set-ITGlueOrganizationStatus.ps1' -1

function Set-ITGlueOrganizationStatus {
<#
    .SYNOPSIS
        Update an organization status

    .DESCRIPTION
        The Set-ITGlueOrganizationStatus cmdlet invokes the PATCH method of the /organization_statuses/{id} endpoint (Update an organization status)

        Updates an organization status in your account. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organization-statuses",
            "attributes": {
              "name": "Inactive in last 6 months"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organization_statuses
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueOrganizationStatus -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organization_statuses/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /organization_statuses/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationStatuses/Set-ITGlueOrganizationStatus.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organization_statuses/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\OrganizationStatuses\Set-ITGlueOrganizationStatus.ps1' 102
#Region '.\Public\OrganizationTypes\Get-ITGlueOrganizationType.ps1' -1

function Get-ITGlueOrganizationType {
<#
    .SYNOPSIS
        List all organization types / Retrieve an organization type

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueOrganizationType cmdlet invokes the GET method of the /organization_types endpoint (List all organization types)

        Returns a list of organization types in your account.

        Example return value:

        {
          "data": [
            {
              "id": "86",
              "type": "organization-types",
              "attributes": {
                "name": "Customer",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "87",
              "type": "organization-types",
              "attributes": {
                "name": "Vendor",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            },
            {
              "id": "88",
              "type": "organization-types",
              "attributes": {
                "name": "Testing Only",
                "created-at": "2016-09-14T17:02:44.000Z",
                "updated-at": "2016-09-14T17:02:44.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueOrganizationType cmdlet invokes the GET method of the /organization_types/{id} endpoint (Retrieve an organization type)

        Returns the details of an existing organization type.

        Example return value:

        {
          "data": {
            "id": "86",
            "type": "organization-types",
            "attributes": {
              "name": "Customer",
              "created-at": "2016-09-14T17:02:44.000Z",
              "updated-at": "2016-09-14T17:02:44.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueOrganizationType

        Returns the result of the /organization_types endpoint

    .EXAMPLE
        Get-ITGlueOrganizationType -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organization_types endpoint

    .EXAMPLE
        Get-ITGlueOrganizationType -AllResults

        Returns every item from the /organization_types endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueOrganizationType -Id 12345

        Returns the result of the /organization_types/{id} endpoint

    .NOTES
        Endpoint : GET /organization_types
        Endpoint : GET /organization_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Get-ITGlueOrganizationType.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/organization_types/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/organization_types"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\OrganizationTypes\Get-ITGlueOrganizationType.ps1' 192
#Region '.\Public\OrganizationTypes\New-ITGlueOrganizationType.ps1' -1

function New-ITGlueOrganizationType {
<#
    .SYNOPSIS
        Create an organization type

    .DESCRIPTION
        The New-ITGlueOrganizationType cmdlet invokes the POST method of the /organization_types endpoint (Create an organization type)

        Creates a new organization type in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organization-types",
            "attributes": {
              "name": "Customer"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organization_types
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueOrganizationType -Data @{} -WhatIf

        Shows the POST request to the /organization_types endpoint without sending it

    .NOTES
        Endpoint : POST /organization_types

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/New-ITGlueOrganizationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organization_types"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\OrganizationTypes\New-ITGlueOrganizationType.ps1' 95
#Region '.\Public\OrganizationTypes\Remove-ITGlueOrganizationType.ps1' -1

function Remove-ITGlueOrganizationType {
<#
    .SYNOPSIS
        Delete the given organization type

    .DESCRIPTION
        The Remove-ITGlueOrganizationType cmdlet invokes the DELETE method of the /organization_types/{id} endpoint (Delete the given organization type)

        Delete the given organization type. Returns 204 if successful. Types actively synced with an adapter cannot be deleted (423). Types referenced by one or more organizations cannot be deleted.

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueOrganizationType -Id 12345 -WhatIf

        Shows the DELETE request to the /organization_types/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /organization_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Remove-ITGlueOrganizationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/organization_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\OrganizationTypes\Remove-ITGlueOrganizationType.ps1' 73
#Region '.\Public\OrganizationTypes\Set-ITGlueOrganizationType.ps1' -1

function Set-ITGlueOrganizationType {
<#
    .SYNOPSIS
        Update an organization type

    .DESCRIPTION
        The Set-ITGlueOrganizationType cmdlet invokes the PATCH method of the /organization_types/{id} endpoint (Update an organization type)

        Updates an organization type in your account. Returns 422 Bad Request error if trying to update an externally synced record.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "organization-types",
            "attributes": {
              "name": "Customer Inactive"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - organization_types
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueOrganizationType -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organization_types/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /organization_types/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/OrganizationTypes/Set-ITGlueOrganizationType.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organization_types/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\OrganizationTypes\Set-ITGlueOrganizationType.ps1' 102
#Region '.\Public\PasswordCategories\Get-ITGluePasswordCategory.ps1' -1

function Get-ITGluePasswordCategory {
<#
    .SYNOPSIS
        List all password categories / Retrieve a password category

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGluePasswordCategory cmdlet invokes the GET method of the /password_categories endpoint (List all password categories)

        Returns a list of password categories in your account.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "password-categories",
              "attributes": {
                "name": "Application",
                "created-at": "2018-02-23T00:57:22.000Z",
                "updated-at": "2018-02-23T00:57:22.000Z",
                "passwords-count": 85
              }
            },
            {
              "id": "2",
              "type": "password-categories",
              "attributes": {
                "name": "Cloud",
                "created-at": "2018-02-23T00:57:22.000Z",
                "updated-at": "2018-02-23T00:57:22.000Z",
                "passwords-count": 91
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGluePasswordCategory cmdlet invokes the GET method of the /password_categories/{id} endpoint (Retrieve a password category)

        Returns the details of an existing password category.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "password-categories",
            "attributes": {
              "name": "Application",
              "created-at": "2018-02-23T00:57:22.000Z",
              "updated-at": "2018-02-23T00:57:22.000Z",
              "passwords-count": 85
            }
          }
        }

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePasswordCategory

        Returns the result of the /password_categories endpoint

    .EXAMPLE
        Get-ITGluePasswordCategory -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /password_categories endpoint

    .EXAMPLE
        Get-ITGluePasswordCategory -AllResults

        Returns every item from the /password_categories endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePasswordCategory -Id 12345

        Returns the result of the /password_categories/{id} endpoint

    .NOTES
        Endpoint : GET /password_categories
        Endpoint : GET /password_categories/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordCategories/Get-ITGluePasswordCategory.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/password_categories/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/password_categories"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\PasswordCategories\Get-ITGluePasswordCategory.ps1' 184
#Region '.\Public\PasswordCategories\New-ITGluePasswordCategory.ps1' -1

function New-ITGluePasswordCategory {
<#
    .SYNOPSIS
        Create a password category

    .DESCRIPTION
        The New-ITGluePasswordCategory cmdlet invokes the POST method of the /password_categories endpoint (Create a password category)

        Creates a new password category in your account. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "password-categories",
            "attributes": {
              "name": "Active Directory"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - password_categories
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGluePasswordCategory -Data @{} -WhatIf

        Shows the POST request to the /password_categories endpoint without sending it

    .NOTES
        Endpoint : POST /password_categories

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordCategories/New-ITGluePasswordCategory.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/password_categories"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\PasswordCategories\New-ITGluePasswordCategory.ps1' 95
#Region '.\Public\PasswordCategories\Set-ITGluePasswordCategory.ps1' -1

function Set-ITGluePasswordCategory {
<#
    .SYNOPSIS
        Update a password category

    .DESCRIPTION
        The Set-ITGluePasswordCategory cmdlet invokes the PATCH method of the /password_categories/{id} endpoint (Update a password category)

        Updates a password category in your account.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "password-categories",
            "attributes": {
              "name": "Windows Server Active Directory"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - password_categories
        - attributes (object):
          - name (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGluePasswordCategory -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /password_categories/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /password_categories/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordCategories/Set-ITGluePasswordCategory.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/password_categories/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\PasswordCategories\Set-ITGluePasswordCategory.ps1' 102
#Region '.\Public\PasswordFolders\Get-ITGluePasswordFolder.ps1' -1

function Get-ITGluePasswordFolder {
<#
    .SYNOPSIS
        List all password folders for a particular organization / Retrieve a password folder for a particular organization

    .DESCRIPTION
        Parameter set [ ByOrganization ] - The Get-ITGluePasswordFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/password_folders endpoint (List all password folders for a particular organization)

        Returns a list of password folders for a specified organization.

        Filtering by parent_id:

        Omit filter[parent_id]        - returns all password folders
        filter[parent_id]=null        - returns all password folders (no filter applied)
        filter[parent_id]=0           - returns only root-level folders
        filter[parent_id]=<id>        - returns direct child folders of the given parent folder

        Note: Only a single value is accepted; comma-separated values are ignored and return empty results

        Password counts:

        passwords-count        - non-archived passwords directly in the folder
        total-passwords-count  - non-archived passwords in the folder and all of its subfolders that the
                                 requesting user can see, the number shown in the web Passwords list.
                                 Only returned when with_total_passwords_count=true is passed.

        Like the web, total-passwords-count only counts the passwords the passwords endpoint lists for the requesting user: deleted passwords, restricted passwords the user has no access to and other users' personal passwords are not counted, and neither are passwords in folders the user can't see. passwords-count does not check permissions and includes deleted passwords, so for a folder without subfolders it can be higher than total-passwords-count.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "password-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/passwords/folder/1",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [],
                "name": "Parent Folder",
                "parent-id": null,
                "created-at": "2019-07-29T14:36:37.000Z",
                "updated-at": "2019-07-29T14:36:37.000Z",
                "passwords-count": 1,
                "total-passwords-count": 3
              }
            },
            {
              "id": "2",
              "type": "password-folders",
              "attributes": {
                "organization-id": 1,
                "organization-name": "Happy Frog",
                "resource-url": "https://example.com/1/passwords/folder/2",
                "restricted": false,
                "my-glue": false,
                "ancestor-ids": [1],
                "name": "Child Folder",
                "parent-id": 1,
                "created-at": "2019-07-30T14:36:37.000Z",
                "updated-at": "2019-07-30T14:36:37.000Z",
                "passwords-count": 2,
                "total-passwords-count": 2
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGluePasswordFolder cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/password_folders/{id} endpoint (Retrieve a password folder for a particular organization)

        Returns the details of an existing password folder. total-passwords-count is only returned when with_total_passwords_count=true is passed.

        Example return value:

        {
          "data": {
            "id": "2",
            "type": "password-folders",
            "attributes": {
              "organization-id": 1,
              "organization-name": "Happy Frog",
              "resource-url": "https://example.com/1/passwords/folder/2",
              "restricted": false,
              "my-glue": false,
              "ancestor-ids": [1],
              "name": "Child Folder",
              "parent-id": 1,
              "created-at": "2019-07-30T14:36:37.000Z",
              "updated-at": "2019-07-30T14:36:37.000Z",
              "passwords-count": 2,
              "total-passwords-count": 2
            }
          }
        }

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER WithTotalPasswordsCount
        When true, adds 'total-passwords-count' to each folder: non-archived passwords the user can see

        in the folder and all subfolders the user can see.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

        Allowed values:
        'user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/password_folders endpoint

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/password_folders endpoint

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/password_folders endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePasswordFolder -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/password_folders/{id} endpoint

    .NOTES
        Endpoint : GET /organizations/{organization_id}/relationships/password_folders
        Endpoint : GET /organizations/{organization_id}/relationships/password_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/Get-ITGluePasswordFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByOrganization')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('with_total_passwords_count')]
        [bool]$WithTotalPasswordsCount,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('user_resource_accesses', 'group_resource_accesses', 'authorized_users', 'ancestors')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'WithTotalPasswordsCount' = 'with_total_passwords_count' }
            }
            default {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]'; 'WithTotalPasswordsCount' = 'with_total_passwords_count' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\PasswordFolders\Get-ITGluePasswordFolder.ps1' 263
#Region '.\Public\PasswordFolders\New-ITGluePasswordFolder.ps1' -1

function New-ITGluePasswordFolder {
<#
    .SYNOPSIS
        Create a password folder for a particular organization

    .DESCRIPTION
        The New-ITGluePasswordFolder cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/password_folders endpoint (Create a password folder for a particular organization)

        Creates a new password folder under the organization specified in the ID parameter. Returns the created object if successful.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "password-folders",
            "attributes": {
              "name": "Child Folder",
              "parent-id": 1,
              "restricted": false
            }
          }
        }

        To create multiple password folders, the JSON object will look something like:

        {
          "data": [
            {
              "type": "password-folders",
              "attributes": {...}
            },
            {
              "type": "password-folders",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

    .PARAMETER Name
        The name of the password folder

        Sets the name attribute of the request body when -Data is not used

    .PARAMETER Restricted
        Restricts the access to the password folder

        Sets the restricted attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGluePasswordFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/password_folders endpoint without sending it

    .NOTES
        Endpoint : POST /organizations/{organization_id}/relationships/password_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/New-ITGluePasswordFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [switch]$Restricted,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data', 'Name', 'Restricted'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('Name')) { $Attributes['name'] = $Name }
            if ($PSBoundParameters.ContainsKey('Restricted')) { $Attributes['restricted'] = $Restricted.IsPresent }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -Name, -Restricted" }
            $HasData = $true
            $RequestData = @{ type = 'password-folders'; attributes = $Attributes }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\PasswordFolders\New-ITGluePasswordFolder.ps1' 140
#Region '.\Public\PasswordFolders\Remove-ITGluePasswordFolder.ps1' -1

function Remove-ITGluePasswordFolder {
<#
    .SYNOPSIS
        Delete multiple password folders for a particular organization

    .DESCRIPTION
        The Remove-ITGluePasswordFolder cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/password_folders endpoint (Delete multiple password folders for a particular organization)

        Deletes one or more specified password folders. Returns the deleted password folders and a 200 status code if successful. Returns 422 Unprocessable Entity error if trying to delete a password folder that has dependent folders or passwords.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "password-folders",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "password-folders",
              "attributes": {
                "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - password_folders
        - attributes (object):
          - id (integer)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGluePasswordFolder -OrganizationId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/password_folders endpoint without sending it

    .NOTES
        Endpoint : DELETE /organizations/{organization_id}/relationships/password_folders

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/Remove-ITGluePasswordFolder.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [int64]$FilterId,

        [Parameter(Mandatory = $false)]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\PasswordFolders\Remove-ITGluePasswordFolder.ps1' 123
#Region '.\Public\PasswordFolders\Set-ITGluePasswordFolder.ps1' -1

function Set-ITGluePasswordFolder {
<#
    .SYNOPSIS
        Update multiple password folders / Update a password folder for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGluePasswordFolder cmdlet invokes the PATCH method of the /password_folders endpoint (Update multiple password folders)

        Updates a list of password folders, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON array with one or more objects:

        {
          "data": [
            {
              "type": "password-folders",
              "attributes": {
                "id": 1,
                "name": "Parent Folder"
              }
            },
            {
              "type": "password-folders",
              "attributes": {
                "id": 2,
                "name": "Child Folder"
              }
            }
          ]
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGluePasswordFolder cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/password_folders/{id} endpoint (Update a password folder for a particular organization)

        Updates the details of an existing password folder.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "password-folders",
            "attributes": {
              "name": "Folder Name"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - password_folders
        - attributes (object):
          - id (integer) - Required identifier for bulk updates
          - name (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - parent_id (integer)
          - restricted (boolean)

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterParentId
        Notes: Comma separated values

    .PARAMETER OrganizationId
        Only required for nested relationships route

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGluePasswordFolder -Data @{} -WhatIf

        Shows the PATCH request to the /password_folders endpoint without sending it

    .EXAMPLE
        Set-ITGluePasswordFolder -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/password_folders/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /password_folders
        Endpoint : PATCH /organizations/{organization_id}/relationships/password_folders/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/PasswordFolders/Set-ITGluePasswordFolder.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [int64]$FilterParentId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/password_folders/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/password_folders"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterId' = 'filter[id]'; 'FilterParentId' = 'filter[parent_id]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\PasswordFolders\Set-ITGluePasswordFolder.ps1' 171
#Region '.\Public\Passwords\Get-ITGluePassword.ps1' -1

function Get-ITGluePassword {
<#
    .SYNOPSIS
        List all passwords in your account / List all passwords for a particular organization / Retrieve a password / Retrieve a password for a particular organization

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGluePassword cmdlet invokes the GET method of the /passwords endpoint (List all passwords in your account)

        Returns a list of passwords for all organizations or for a specified organization.

        Use 'filter[password_folder_id]' to scope passwords by folder. Passing 'null' or an empty value returns all passwords, '0' returns root folder passwords, and a positive folder id returns passwords in that folder.

        Example return value:

        {
          "data": [
            {
              "id": "54",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/541",
                "restricted": false,
                "my-glue": false,
                "name": "Office 365 Admin",
                "autofill-selectors": null,
                "username": "tech@happyfrog.itglue.com",
                "url": "https://login.itglue.com/",
                "notes": "Admin account for all Office 365 users at Happy Frog.",
                "password-updated-at": "2017-08-24T00:34:40.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2014-07-02T21:36:45.000Z",
                "updated-at": "2018-01-30T22:32:34.000Z"
              }
            },
            {
              "id": "69",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/6970",
                "restricted": true,
                "my-glue": false,
                "name": "Pre-Shared Key",
                "autofill-selectors": null,
                "username": null,
                "url": null,
                "notes": null,
                "password-updated-at": "2016-07-25T21:06:00.000Z",
                "updated-by": null,
                "resource-id": 28631,
                "resource-type": "flexible-asset-trait",
                "cached-resource-type-name": "Wireless",
                "cached-resource-name": "Detroit Office Wireless",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2014-12-15T18:09:34.000Z",
                "updated-at": "2018-01-30T22:34:16.000Z"
              }
            },
            {
              "id": "177",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/17702",
                "restricted": false,
                "my-glue": false,
                "name": "GoDaddy SSL Account",
                "autofill-selectors": null,
                "username": "admin",
                "url": "https://example.com",
                "notes": null,
                "password-updated-at": "2017-08-01T19:08:24.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2015-03-05T16:25:40.000Z",
                "updated-at": "2018-01-30T22:32:40.000Z"
              }
            },
            {
              "id": "222",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/222232",
                "restricted": false,
                "my-glue": false,
                "name": "UPS Web Interface",
                "autofill-selectors": null,
                "username": "administrator",
                "password": "p4ssw0rd",
                "url": "http://10.10.10.5:5020",
                "notes": null,
                "password-updated-at": "2015-12-16T00:56:49.000Z",
                "updated-by": 44234,
                "resource-id": 2282563,
                "resource-type": "Configuration",
                "cached-resource-type-name": "Configuration",
                "cached-resource-name": "HF-SF-UPS01",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2015-12-16T00:56:49.000Z",
                "updated-at": "2017-12-22T12:31:40.000Z"
              }
            }
          ]
        }

        Parameter set [ ByOrganization ] - The Get-ITGluePassword cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/passwords endpoint (List all passwords for a particular organization)

        Returns a list of passwords for all organizations or for a specified organization.

        Use 'filter[password_folder_id]' to scope passwords by folder. Passing 'null' or an empty value returns all passwords, '0' returns root folder passwords, and a positive folder id returns passwords in that folder.

        Example return value:

        {
          "data": [
            {
              "id": "54",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/541",
                "restricted": false,
                "my-glue": false,
                "name": "Office 365 Admin",
                "autofill-selectors": null,
                "username": "tech@happyfrog.itglue.com",
                "url": "https://login.itglue.com/",
                "notes": "Admin account for all Office 365 users at Happy Frog.",
                "password-updated-at": "2017-08-24T00:34:40.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2014-07-02T21:36:45.000Z",
                "updated-at": "2018-01-30T22:32:34.000Z"
              }
            },
            {
              "id": "69",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/6970",
                "restricted": true,
                "my-glue": false,
                "name": "Pre-Shared Key",
                "autofill-selectors": null,
                "username": null,
                "url": null,
                "notes": null,
                "password-updated-at": "2016-07-25T21:06:00.000Z",
                "updated-by": null,
                "resource-id": 28631,
                "resource-type": "flexible-asset-trait",
                "cached-resource-type-name": "Wireless",
                "cached-resource-name": "Detroit Office Wireless",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2014-12-15T18:09:34.000Z",
                "updated-at": "2018-01-30T22:34:16.000Z"
              }
            },
            {
              "id": "177",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/17702",
                "restricted": false,
                "my-glue": false,
                "name": "GoDaddy SSL Account",
                "autofill-selectors": null,
                "username": "admin",
                "url": "https://example.com",
                "notes": null,
                "password-updated-at": "2017-08-01T19:08:24.000Z",
                "updated-by": 4444,
                "resource-id": null,
                "resource-type": null,
                "cached-resource-type-name": null,
                "cached-resource-name": null,
                "password-category-id": 15,
                "password-category-name": "Cloud",
                "created-at": "2015-03-05T16:25:40.000Z",
                "updated-at": "2018-01-30T22:32:40.000Z"
              }
            },
            {
              "id": "222",
              "type": "passwords",
              "attributes": {
                "organization-id": 2,
                "organization-name": "Happy Frog",
                "resource-url": "http://example.com/1013/passwords/222232",
                "restricted": false,
                "my-glue": false,
                "name": "UPS Web Interface",
                "autofill-selectors": null,
                "username": "administrator",
                "password": "p4ssw0rd",
                "url": "http://10.10.10.5:5020",
                "notes": null,
                "password-updated-at": "2015-12-16T00:56:49.000Z",
                "updated-by": 44234,
                "resource-id": 2282563,
                "resource-type": "Configuration",
                "cached-resource-type-name": "Configuration",
                "cached-resource-name": "HF-SF-UPS01",
                "password-category-id": null,
                "password-category-name": null,
                "created-at": "2015-12-16T00:56:49.000Z",
                "updated-at": "2017-12-22T12:31:40.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGluePassword cmdlet invokes the GET method of the /passwords/{id} endpoint (Retrieve a password)

        Returns the details of an existing password.

        Example return value:

        {
          "data": {
            "id": "54",
            "type": "passwords",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "http://example.com/1013/passwords/541",
              "restricted": false,
              "my-glue": false,
              "name": "Office 365 Admin",
              "autofill-selectors": null,
              "username": "tech@happyfrog.itglue.com",
              "password": "p4ssw0rd",
              "url": "https://login.itglue.com/",
              "notes": "Admin account for all Office 365 users at Happy Frog.",
              "password-updated-at": "2017-08-24T00:34:40.000Z",
              "updated-by": 4444,
              "resource-id": null,
              "resource-type": null,
              "cached-resource-type-name": null,
              "cached-resource-name": null,
              "password-category-id": 15,
              "password-category-name": "Cloud",
              "created-at": "2014-07-02T21:36:45.000Z",
              "updated-at": "2018-01-30T22:32:34.000Z",
              "is-live": true
            }
          }
        }

        Parameter set [ ByOrganizationById ] - The Get-ITGluePassword cmdlet invokes the GET method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Retrieve a password for a particular organization)

        Returns the details of an existing password.

        Example return value:

        {
          "data": {
            "id": "54",
            "type": "passwords",
            "attributes": {
              "organization-id": 2,
              "organization-name": "Happy Frog",
              "resource-url": "http://example.com/1013/passwords/541",
              "restricted": false,
              "my-glue": false,
              "name": "Office 365 Admin",
              "autofill-selectors": null,
              "username": "tech@happyfrog.itglue.com",
              "password": "p4ssw0rd",
              "url": "https://login.itglue.com/",
              "notes": "Admin account for all Office 365 users at Happy Frog.",
              "password-updated-at": "2017-08-24T00:34:40.000Z",
              "updated-by": 4444,
              "resource-id": null,
              "resource-type": null,
              "cached-resource-type-name": null,
              "cached-resource-name": null,
              "password-category-id": 15,
              "password-category-name": "Cloud",
              "created-at": "2014-07-02T21:36:45.000Z",
              "updated-at": "2018-01-30T22:32:34.000Z",
              "is-live": true
            }
          }
        }

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterCachedResourceName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPasswordCategoryId
        Notes: Comma separated values

    .PARAMETER FilterPasswordFolderId
        Notes: Comma separated values

    .PARAMETER FilterUrl
        Notes: Comma separated values

    .PARAMETER Include
        Notes: Comma separated values

        Allowed values: 'network_glue_networks', 'attachments', 'rotatable_password', 'updater', 'shared_links', 'active_shared_links', 'user_resource_accesses', 'group_resource_accesses'

        Allowed values:
        'network_glue_networks', 'attachments', 'rotatable_password', 'updater', 'shared_links', 'active_shared_links', 'user_resource_accesses', 'group_resource_accesses'

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'username', 'url', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'username', '-username', 'url', '-url', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ShowPassword
        defaults to 'true', Can be set to 'false' to not return the password

    .PARAMETER VersionId
        Set the password's version ID to return it's revision

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePassword

        Returns the result of the /passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -AllResults

        Returns every item from the /passwords endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345

        Returns the result of the /organizations/{organization_id}/relationships/passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /organizations/{organization_id}/relationships/passwords endpoint

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345 -AllResults

        Returns every item from the /organizations/{organization_id}/relationships/passwords endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePassword -Id 12345

        Returns the result of the /passwords/{id} endpoint

    .EXAMPLE
        Get-ITGluePassword -OrganizationId 12345 -Id 12345

        Returns the result of the /organizations/{organization_id}/relationships/passwords/{id} endpoint

    .NOTES
        Endpoint : GET /passwords
        Endpoint : GET /organizations/{organization_id}/relationships/passwords
        Endpoint : GET /passwords/{id}
        Endpoint : GET /organizations/{organization_id}/relationships/passwords/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/Get-ITGluePassword.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterCachedResourceName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterPasswordCategoryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [int64]$FilterPasswordFolderId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [string]$FilterUrl,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [ValidateSet('network_glue_networks', 'attachments', 'rotatable_password', 'updater', 'shared_links', 'active_shared_links', 'user_resource_accesses', 'group_resource_accesses')]
        [string[]]$Include,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [ValidateSet('name', '-name', 'username', '-username', 'url', '-url', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('show_password')]
        [bool]$ShowPassword,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('version_id')]
        [int64]$VersionId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id' -NameMap @{ 'ShowPassword' = 'show_password'; 'VersionId' = 'version_id' }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id' -NameMap @{ 'ShowPassword' = 'show_password'; 'VersionId' = 'version_id' }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Passwords\Get-ITGluePassword.ps1' 572
#Region '.\Public\Passwords\New-ITGluePassword.ps1' -1

function New-ITGluePassword {
<#
    .SYNOPSIS
        Create a password / Create a password for a particular organization

    .DESCRIPTION
        Parameter set [ Create ] - The New-ITGluePassword cmdlet invokes the POST method of the /passwords endpoint (Create a password)

        Creates a password under the organization specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple passwords to an organization in bulk.

        Keep in mind that you can create general and embedded passwords with this endpoint: If the 'resource-id' and 'resource-type' attributes are NOT provided, IT Glue assumes the password is a general password. If the 'resource-id' and 'resource-type' attributes are provided, IT Glue assumes the password is an embedded password. Learn more about the difference between general and embedded passwords in [this article](https://help.itglue.kaseya.com/help/Content/2-using/security/choosing-between-general-and-embedded-passwords.html).

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "passwords",
            "attributes": {
              "name": "Meraki Dashboard Administrator Login",
              "username": "dashboardadmin@happyfrog.itglue.com",
              "password": "p4ssw0rd",
              "otpSecret":"SAFDSAFDSADFASDFASDF",
              "url": "https://meraki.itglue.com/secure/login/dashboard_login",
              "notes": "Admin credentials for Happy Frog's Meraki account.",
              "password-category-id": 71326,
              "password-category-name": "Wireless",
            }
          }
        }

        To create multiple passwords, the JSON object will look something like:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {...}
            },
            {
              "type": "passwords",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ByOrganization ] - The New-ITGluePassword cmdlet invokes the POST method of the /organizations/{organization_id}/relationships/passwords endpoint (Create a password for a particular organization)

        Creates a password under the organization specified in the ID parameter. Returns the created object if successful. Use the nested relationships route to add multiple passwords to an organization in bulk.

        Keep in mind that you can create general and embedded passwords with this endpoint: If the 'resource-id' and 'resource-type' attributes are NOT provided, IT Glue assumes the password is a general password. If the 'resource-id' and 'resource-type' attributes are provided, IT Glue assumes the password is an embedded password. Learn more about the difference between general and embedded passwords in [this article](https://help.itglue.kaseya.com/help/Content/2-using/security/choosing-between-general-and-embedded-passwords.html).

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "passwords",
            "attributes": {
              "name": "Meraki Dashboard Administrator Login",
              "username": "dashboardadmin@happyfrog.itglue.com",
              "password": "p4ssw0rd",
              "otpSecret":"SAFDSAFDSADFASDFASDF",
              "url": "https://meraki.itglue.com/secure/login/dashboard_login",
              "notes": "Admin credentials for Happy Frog's Meraki account.",
              "password-category-id": 71326,
              "password-category-name": "Wireless",
            }
          }
        }

        To create multiple passwords, the JSON object will look something like:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {...}
            },
            {
              "type": "passwords",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - passwords
        - attributes (object):
          - archived (boolean)
          - autofill_selectors (string) - Used for identification of fields for password autofill
          - generated_password_type (string) - This value indicates if the user is using the complex password feature, and if the password is complex or pronounceable.
          - id (integer) - Required identifier for bulk updates
          - is_live (boolean) - Used for understanding - is this a live version of the password or not.
          - name (string)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - otp_secret (string) - One Time Password secret
          - password (string)
          - password_category_id (integer)
          - password_updated_at (string) - Date the password last changed
          - resource_id (integer) - Must be used together with 'resource_type'
          - resource_type (string) - Must be used together with 'resource_id'
          - restricted (boolean)
          - shareable (boolean) - Indicates if password is can be shared with Secure Password Sharing feature.
          - url (string)
          - username (string)

    .PARAMETER ShowPassword
        defaults to 'false', Can be set to 'true' to return the password

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGluePassword -Data @{} -WhatIf

        Shows the POST request to the /passwords endpoint without sending it

    .EXAMPLE
        New-ITGluePassword -OrganizationId 12345 -Data @{} -WhatIf

        Shows the POST request to the /organizations/{organization_id}/relationships/passwords endpoint without sending it

    .NOTES
        Endpoint : POST /passwords
        Endpoint : POST /organizations/{organization_id}/relationships/passwords

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/New-ITGluePassword.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganization')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganization')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'Create')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganization')]
        [Alias('show_password')]
        [bool]$ShowPassword,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ByOrganization' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Data' -NameMap @{ 'ShowPassword' = 'show_password' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'ShowPassword' = 'show_password' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Passwords\New-ITGluePassword.ps1' 209
#Region '.\Public\Passwords\Remove-ITGluePassword.ps1' -1

function Remove-ITGluePassword {
<#
    .SYNOPSIS
        Delete multiple passwords / Delete a password / Delete multiple passwords for a particular organization

    .DESCRIPTION
        Parameter set [ BulkDestroy ] - The Remove-ITGluePassword cmdlet invokes the DELETE method of the /passwords endpoint (Delete multiple passwords)

        Deletes one or more specified passwords. Returns the deleted passwords and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "passwords",
              "attributes": {
                 "id": 24
              }
            }
          ]
        }

        Parameter set [ ById ] - The Remove-ITGluePassword cmdlet invokes the DELETE method of the /passwords/{id} endpoint (Delete a password)

        Destroys a single password with its ID. Returns a 204 status code if successful.

        Parameter set [ ByOrganizationById ] - The Remove-ITGluePassword cmdlet invokes the DELETE method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Delete multiple passwords for a particular organization)

        Deletes one or more specified passwords. Returns the deleted passwords and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {
                 "id": 2
              }
            },
            {
              "type": "passwords",
              "attributes": {
                 "id": 24
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - passwords
        - attributes (object):
          - id (integer)

    .PARAMETER FilterArchived
        Notes: Comma separated values

    .PARAMETER FilterCachedResourceName
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterPasswordCategoryId
        Notes: Comma separated values

    .PARAMETER FilterPasswordFolderId
        Notes: Comma separated values

    .PARAMETER FilterUrl
        Notes: Comma separated values

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGluePassword -Data @{} -WhatIf

        Shows the DELETE request to the /passwords endpoint without sending it

    .EXAMPLE
        Remove-ITGluePassword -Id 12345 -WhatIf

        Shows the DELETE request to the /passwords/{id} endpoint without sending it

    .EXAMPLE
        Remove-ITGluePassword -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /organizations/{organization_id}/relationships/passwords/{id} endpoint without sending it

    .NOTES
        Endpoint : DELETE /passwords
        Endpoint : DELETE /passwords/{id}
        Endpoint : DELETE /organizations/{organization_id}/relationships/passwords/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/Remove-ITGluePassword.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkDestroy', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [bool]$FilterArchived,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterCachedResourceName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterPasswordCategoryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [int64]$FilterPasswordFolderId,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkDestroy')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [string]$FilterUrl,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'FilterArchived' = 'filter[archived]'; 'FilterCachedResourceName' = 'filter[cached_resource_name]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterPasswordCategoryId' = 'filter[password_category_id]'; 'FilterPasswordFolderId' = 'filter[password_folder_id]'; 'FilterUrl' = 'filter[url]' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Passwords\Remove-ITGluePassword.ps1' 230
#Region '.\Public\Passwords\Set-ITGluePassword.ps1' -1

function Set-ITGluePassword {
<#
    .SYNOPSIS
        Update multiple passwords / Update a password / Update a password for a particular organization

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /passwords endpoint (Update multiple passwords)

        Updates a list of passwords, also known as bulk updating. Bulk updates using a nested relationships route are not supported.

        The bulk update PATCH format is one that is similar to the response returned from a GET on a list resource. It will accept a partial representation of objects, as long as the required parameters are present. Any attributes you don't specify will remain unchanged.

        When Copilot Smart Assist triggers this endpoint, prefer calling 'PATCH /api/v1/copilot_smart_assist/passwords', which automatically routes to this action and applies the appropriate logging context. Legacy clients can keep using '/api/passwords' and include 'copilot_smart_assist=true' alongside the data payload to ensure activity logs and metrics are attributed to Copilot Smart Assist. Standard bulk updates can omit this flag.

        The request body must contain a JSON array with one or more objects, for example:

        {
          "data": [
            {
              "type": "passwords",
              "attributes": {...}
            },
            {
              "type": "passwords",
              "attributes": {...}
            }
          ]
        }

        Parameter set [ ById ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /passwords/{id} endpoint (Update a password)

        Updates the details of an existing password.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "passwords",
            "name": "Meraki Dashboard Administrator Login"
          }
        }

        Parameter set [ ByOrganizationById ] - The Set-ITGluePassword cmdlet invokes the PATCH method of the /organizations/{organization_id}/relationships/passwords/{id} endpoint (Update a password for a particular organization)

        Updates the details of an existing password.

        A PATCH request does not require that the entire object resource with all of its attributes be enclosed. Any attributes you don't specify will remain unchanged.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "passwords",
            "name": "Meraki Dashboard Administrator Login"
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - passwords
        - attributes (object):
          - archived (boolean)
          - autofill_selectors (string) - Used for identification of fields for password autofill
          - generated_password_type (string) - This value indicates if the user is using the complex password feature, and if the password is complex or pronounceable.
          - id (integer) - Required identifier for bulk updates
          - is_live (boolean) - Used for understanding - is this a live version of the password or not.
          - name (string)
          - notes (string)
          - organization_id (integer) - Not required when using nested relationship routes
          - otp_secret (string) - One Time Password secret
          - password (string)
          - password_category_id (integer)
          - password_updated_at (string) - Date the password last changed
          - restricted (boolean)
          - shareable (boolean) - Indicates if password is can be shared with Secure Password Sharing feature.
          - url (string)
          - username (string)

    .PARAMETER CopilotSmartAssist
        Set to true for Copilot Smart Assist initiated bulk updates so activity logs reflect that context.

        May also be sent at the JSON body root.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER ShowPassword
        defaults to 'false', Can be set to 'true' to return the password

    .PARAMETER OrganizationId
        Only required for nested relationships route

        Notes: Must be a valid Organization Id in your Account

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGluePassword -Data @{} -WhatIf

        Shows the PATCH request to the /passwords endpoint without sending it

    .EXAMPLE
        Set-ITGluePassword -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /passwords/{id} endpoint without sending it

    .EXAMPLE
        Set-ITGluePassword -OrganizationId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /organizations/{organization_id}/relationships/passwords/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /passwords
        Endpoint : PATCH /passwords/{id}
        Endpoint : PATCH /organizations/{organization_id}/relationships/passwords/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Passwords/Set-ITGluePassword.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByOrganizationById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByOrganizationById')]
        [Alias('organization_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$OrganizationId,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByOrganizationById')]
        [object]$Data,

        [Parameter(Mandatory = $false, ParameterSetName = 'BulkUpdate')]
        [Alias('copilot_smart_assist')]
        [bool]$CopilotSmartAssist,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByOrganizationById')]
        [Alias('show_password')]
        [bool]$ShowPassword,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data' -NameMap @{ 'ShowPassword' = 'show_password' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            'ByOrganizationById' {
                $ResourceUri = "/organizations/$([System.Uri]::EscapeDataString($OrganizationId))/relationships/passwords/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'OrganizationId', 'Id', 'Data' -NameMap @{ 'ShowPassword' = 'show_password' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/passwords"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data' -NameMap @{ 'CopilotSmartAssist' = 'copilot_smart_assist' }
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Passwords\Set-ITGluePassword.ps1' 211
#Region '.\Public\Platforms\Get-ITGluePlatform.ps1' -1

function Get-ITGluePlatform {
<#
    .SYNOPSIS
        List all platforms / Retrieve a platform

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGluePlatform cmdlet invokes the GET method of the /platforms endpoint (List all platforms)

        Returns a list of supported platforms.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "platforms",
               "attributes": {
                "name": "Mac OS",
                "created-at": "2016-10-12T21:15:00.000Z",
                "updated-at": "2016-10-12T21:15:00.000Z"
              }
            },
            {
              "id": "2",
              "type": "platforms",
              "attributes": {
                "name": "Windows",
                "created-at": "2016-10-12T21:15:00.000Z",
                "updated-at": "2016-10-12T21:15:00.000Z"
              }
             },
             {
               "id": "3",
               "type": "platforms",
               "attributes": {
                 "name": "Linux",
                 "created-at": "2016-10-12T21:15:00.000Z",
                 "updated-at": "2016-10-12T21:15:00.000Z"
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGluePlatform cmdlet invokes the GET method of the /platforms/{id} endpoint (Retrieve a platform)

        Returns details of one of the supported platforms.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "platforms",
            "attributes": {
              "name": "Mac OS",
              "created-at": "2016-10-12T21:15:00.000Z",
              "updated-at": "2016-10-12T21:15:00.000Z"
            }
          }
        }

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGluePlatform

        Returns the result of the /platforms endpoint

    .EXAMPLE
        Get-ITGluePlatform -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /platforms endpoint

    .EXAMPLE
        Get-ITGluePlatform -AllResults

        Returns every item from the /platforms endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGluePlatform -Id 12345

        Returns the result of the /platforms/{id} endpoint

    .NOTES
        Endpoint : GET /platforms
        Endpoint : GET /platforms/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Platforms/Get-ITGluePlatform.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/platforms/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            default {
                $ResourceUri = "/platforms"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Platforms\Get-ITGluePlatform.ps1' 192
#Region '.\Public\Regions\Get-ITGlueRegion.ps1' -1

function Get-ITGlueRegion {
<#
    .SYNOPSIS
        List all regions / List all regions for a particular country / Retrieve a region / Retrieve a region for a paricular country

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /regions endpoint (List all regions)

        Returns a list of supported regions.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "regions",
              "attributes": {
                "name": "Alberta",
                "iso": "AB",
                "country-id": 1
              }
            },
            {
              "id": "2",
              "type": "regions",
              "attributes": {
                "name": "British Columbia",
                "iso": "BC",
                "country-id": 1
              }
            },
            {
              "id": "3",
              "type": "regions",
              "attributes": {
                "name": "Manitoba",
                "iso": "MB",
                "country-id": 1
              }
            }
          ]
        }

        Parameter set [ ByCountry ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /countries/{country_id}/relationships/regions endpoint (List all regions for a particular country)

        Returns a list of supported regions.

        Example return value:

        {
          "data": [
            {
              "id": "1",
              "type": "regions",
              "attributes": {
                "name": "Alberta",
                "iso": "AB",
                "country-id": 1
              }
            },
            {
              "id": "2",
              "type": "regions",
              "attributes": {
                "name": "British Columbia",
                "iso": "BC",
                "country-id": 1
              }
            },
            {
              "id": "3",
              "type": "regions",
              "attributes": {
                "name": "Manitoba",
                "iso": "MB",
                "country-id": 1
              }
            }
          ]
        }

        Parameter set [ ById ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /regions/{id} endpoint (Retrieve a region)

        Returns the details of one of the supported regions.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "regions",
            "attributes": {
              "name": "Alberta",
              "iso": "AB",
              "country-id": 1
            }
          }
        }

        Parameter set [ ByCountryById ] - The Get-ITGlueRegion cmdlet invokes the GET method of the /countries/{country_id}/relationships/regions/{id} endpoint (Retrieve a region for a paricular country)

        Returns the details of one of the supported regions.

        Example return value:

        {
          "data": {
            "id": "1",
            "type": "regions",
            "attributes": {
              "name": "Alberta",
              "iso": "AB",
              "country-id": 1
            }
          }
        }

    .PARAMETER FilterCountryId
        Notes: Comma separated values

    .PARAMETER FilterIso
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER CountryId
        Only required for nested relationships route.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueRegion

        Returns the result of the /regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -AllResults

        Returns every item from the /regions endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345

        Returns the result of the /countries/{country_id}/relationships/regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345 -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /countries/{country_id}/relationships/regions endpoint

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345 -AllResults

        Returns every item from the /countries/{country_id}/relationships/regions endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueRegion -Id 12345

        Returns the result of the /regions/{id} endpoint

    .EXAMPLE
        Get-ITGlueRegion -CountryId 12345 -Id 12345

        Returns the result of the /countries/{country_id}/relationships/regions/{id} endpoint

    .NOTES
        Endpoint : GET /regions
        Endpoint : GET /countries/{country_id}/relationships/regions
        Endpoint : GET /regions/{id}
        Endpoint : GET /countries/{country_id}/relationships/regions/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Regions/Get-ITGlueRegion.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByCountry')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByCountryById')]
        [Alias('country_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$CountryId,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [Parameter(Mandatory = $true, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'ByCountryById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [int64]$FilterCountryId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [string]$FilterIso,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [ValidateSet('name', '-name', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'ByCountry')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ByCountry' {
                $ResourceUri = "/countries/$([System.Uri]::EscapeDataString($CountryId))/relationships/regions"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'CountryId' -NameMap @{ 'FilterCountryId' = 'filter[country_id]'; 'FilterIso' = 'filter[iso]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
            'ById' {
                $ResourceUri = "/regions/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id'
            }
            'ByCountryById' {
                $ResourceUri = "/countries/$([System.Uri]::EscapeDataString($CountryId))/relationships/regions/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'CountryId', 'Id'
            }
            default {
                $ResourceUri = "/regions"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterCountryId' = 'filter[country_id]'; 'FilterIso' = 'filter[iso]'; 'FilterName' = 'filter[name]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Regions\Get-ITGlueRegion.ps1' 308
#Region '.\Public\RelatedItems\New-ITGlueRelatedItem.ps1' -1

function New-ITGlueRelatedItem {
<#
    .SYNOPSIS
        Create a related item

    .DESCRIPTION
        The New-ITGlueRelatedItem cmdlet invokes the POST method of the /{resource_type}/{resource_id}/relationships/related_items endpoint (Create a related item)

        Creates a related item. Returns the created object if successful. Can also be used to add multiple related items to an asset in bulk.

        The create action is directional from source item to destination item(s). The source item is the item that matches the 'resource_type' and 'resource_id' in the URL. The destination item(s) are the items that match the 'destination_type' and 'destination_id' in the JSON object.

        The request body must contain a JSON object, for example:

        {
          "data" : {
            "type": "related_items",
            "attributes": {
              "destination_id" : "1",
              "destination_type" : "SSL Certificate",
              "notes": "some notes",
              "via_copilot": true
            }
          }
        }

        To create multiple related items, the JSON object will look something like:

        {
          "data" : [
            {
              "type": "related_items",
              "attributes": {
                "destination_id" : "1",
                "destination_type" : "SSL Certificate",
                "notes": "some notes",
                "via_copilot": true
              }
            },
            {
              "type": "related_items",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueRelatedItem -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the POST request to the /{resource_type}/{resource_id}/relationships/related_items endpoint without sending it

    .NOTES
        Endpoint : POST /{resource_type}/{resource_id}/relationships/related_items

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/New-ITGlueRelatedItem.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/related_items"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\RelatedItems\New-ITGlueRelatedItem.ps1' 135
#Region '.\Public\RelatedItems\Remove-ITGlueRelatedItem.ps1' -1

function Remove-ITGlueRelatedItem {
<#
    .SYNOPSIS
        Delete multiple related items

    .DESCRIPTION
        The Remove-ITGlueRelatedItem cmdlet invokes the DELETE method of the /{resource_type}/{resource_id}/relationships/related_items endpoint (Delete multiple related items)

        Deletes one or more specified related items. Returns the deleted related items and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "related_items",
              "attributes": {
                "id": 2
              }
            },
            {
              "type": "related_items",
              "attributes": {
                "id": 4
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - related_items
        - attributes (object):
          - id (integer)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueRelatedItem -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /{resource_type}/{resource_id}/relationships/related_items endpoint without sending it

    .NOTES
        Endpoint : DELETE /{resource_type}/{resource_id}/relationships/related_items

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/Remove-ITGlueRelatedItem.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/related_items"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\RelatedItems\Remove-ITGlueRelatedItem.ps1' 123
#Region '.\Public\RelatedItems\Set-ITGlueRelatedItem.ps1' -1

function Set-ITGlueRelatedItem {
<#
    .SYNOPSIS
        Update an related item for a particular resource

    .DESCRIPTION
        The Set-ITGlueRelatedItem cmdlet invokes the PATCH method of the /{resource_type}/{resource_id}/relationships/related_items/{id} endpoint (Update an related item for a particular resource)

        Updates the details of an existing related item. Only the related item notes that are displayed on the asset view screen can be changed.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "related_items",
            "attributes": {
              "notes": "new notes"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - related_items
        - attributes (object):
          - id (integer)
          - notes (string)

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueRelatedItem -ResourceType 'checklists' -ResourceId 12345 -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /{resource_type}/{resource_id}/relationships/related_items/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /{resource_type}/{resource_id}/relationships/related_items/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/RelatedItems/Set-ITGlueRelatedItem.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'checklist_templates', 'configurations', 'contacts', 'documents', 'domains', 'folders', 'locations', 'passwords', 'ssl_certificates', 'flexible_assets', 'tickets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $true, Position = 2, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/related_items/$([System.Uri]::EscapeDataString($Id))"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Id', 'Data'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\RelatedItems\Set-ITGlueRelatedItem.ps1' 123
#Region '.\Public\ResourceAccesses\New-ITGlueResourceAccess.ps1' -1

function New-ITGlueResourceAccess {
<#
    .SYNOPSIS
        Create resource accesses for a particular resource

    .DESCRIPTION
        The New-ITGlueResourceAccess cmdlet invokes the POST method of the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint (Create resource accesses for a particular resource)

        Add user/group resource accesses to the resource specified in the ID parameter. All user/groups accessible by an API key can be used to assign resource accesses. Returns the created object(s) if successful. Multiple user/group resource accesses can be created in bulk.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "resource-accesses",
            "attributes": {
              "accessor-type": "User",
              "accessor-id": 1
            }
          }
        }

        To create multiple resource accesses, the JSON object will look something like:

        {
          "data": [
            {
              "type": "resource-accesses",
              "attributes": {
                "accessor-type": "User",
                "accessor-id": 1
              }
            },
            {
              "type": "resource-accesses",
              "attributes": {...}
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

    .PARAMETER AccessorType
        The type of the accessor that is given access

        Sets the accessor-type attribute of the request body when -Data is not used

        Allowed values:
        'User', 'Group'

    .PARAMETER AccessorId
        The ID of the user or group that is given access

        Sets the accessor-id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        New-ITGlueResourceAccess -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the POST request to the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint without sending it

    .NOTES
        Endpoint : POST /{resource_type}/{resource_id}/relationships/resource_accesses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ResourceAccesses/New-ITGlueResourceAccess.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('User', 'Group')]
        [string]$AccessorType,

        [Parameter(Mandatory = $false)]
        [int64]$AccessorId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/resource_accesses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data', 'AccessorType', 'AccessorId'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('AccessorType')) { $Attributes['accessor-type'] = $AccessorType }
            if ($PSBoundParameters.ContainsKey('AccessorId')) { $Attributes['accessor-id'] = $AccessorId }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -AccessorType, -AccessorId" }
            $HasData = $true
            $RequestData = @{ type = 'resource-accesses'; attributes = $Attributes }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ResourceAccesses\New-ITGlueResourceAccess.ps1' 158
#Region '.\Public\ResourceAccesses\Remove-ITGlueResourceAccess.ps1' -1

function Remove-ITGlueResourceAccess {
<#
    .SYNOPSIS
        Delete multiple resource accesses

    .DESCRIPTION
        The Remove-ITGlueResourceAccess cmdlet invokes the DELETE method of the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint (Delete multiple resource accesses)

        Deletes one or more specified resource accesses. Returns the deleted resource accesses and a 200 status code if successful.

        Below is a sample request body with a JSON array to delete multiple objects:

        {
          "data": [
            {
              "type": "resource-accesses",
              "attributes": {
                "accessor-type": "User",
                "accessor-id": 1
              }
            },
            {
              "type": "resource-accesses",
              "attributes": {
                "accessor-type": "Group",
                "accessor-id": 2
              }
            }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - resource-accesses
        - attributes (object):
          - accessor_id (integer)
          - accessor_type (string)

    .PARAMETER AccessorType
        The type of the accessor whose access is removed

        Sets the accessor-type attribute of the request body when -Data is not used

        Allowed values:
        'User', 'Group'

    .PARAMETER AccessorId
        The ID of the user or group whose access is removed

        Sets the accessor-id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Remove-ITGlueResourceAccess -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the DELETE request to the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint without sending it

    .NOTES
        Endpoint : DELETE /{resource_type}/{resource_id}/relationships/resource_accesses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ResourceAccesses/Remove-ITGlueResourceAccess.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('User', 'Group')]
        [string]$AccessorType,

        [Parameter(Mandatory = $false)]
        [int64]$AccessorId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/resource_accesses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data', 'AccessorType', 'AccessorId'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('AccessorType')) { $Attributes['accessor-type'] = $AccessorType }
            if ($PSBoundParameters.ContainsKey('AccessorId')) { $Attributes['accessor-id'] = $AccessorId }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -AccessorType, -AccessorId" }
            $HasData = $true
            $RequestData = @{ type = 'resource-accesses'; attributes = $Attributes }
        }

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ResourceAccesses\Remove-ITGlueResourceAccess.ps1' 155
#Region '.\Public\ResourceAccesses\Set-ITGlueResourceAccess.ps1' -1

function Set-ITGlueResourceAccess {
<#
    .SYNOPSIS
        Update resource accesses for a particular resource

    .DESCRIPTION
        The Set-ITGlueResourceAccess cmdlet invokes the PATCH method of the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint (Update resource accesses for a particular resource)

        Edit user/group resource accesses to a resource. The "accessor-type" can be "User" or "Group", depending on who is being granted access to the resource. The "accessor-id" is the id value for the "Group" or "User" being granted access.

        All resource-accesses are replaced by the supplied payload, and any pre-existing resource-accesses not included by the new collection are deleted.

        Returns the updated list of "resource accesses" for the resource and a 200 status code if successful.

        Below is a sample request body with a JSON array to update a resource's access.

        {
          "data": [
              {
                "type": "resource-accesses",
                "attributes": {
                  "accessor-id": 2,
                  "accessor-type": "User"
                }
              },
              {
                "type": "resource-accesses",
                "attributes": {
                  "accessor-id": 1,
                  "accessor-type": "Group"
                }
              },
              {
                "type": "resource-accesses",
                "attributes": {...}
              }
          ]
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER ResourceType
        The resource type of the parent resource

        Allowed values:
        'checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets'

    .PARAMETER ResourceId
        The resource id of the parent resource.

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - resource-accesses
        - attributes (object):
          - accessor_id (integer)
          - accessor_type (string)

    .PARAMETER AccessorType
        The type of the accessor whose access is changed

        Sets the accessor-type attribute of the request body when -Data is not used

        Allowed values:
        'User', 'Group'

    .PARAMETER AccessorId
        The ID of the user or group whose access is changed

        Sets the accessor-id attribute of the request body when -Data is not used

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueResourceAccess -ResourceType 'checklists' -ResourceId 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /{resource_type}/{resource_id}/relationships/resource_accesses endpoint without sending it

    .NOTES
        Endpoint : PATCH /{resource_type}/{resource_id}/relationships/resource_accesses

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/ResourceAccesses/Set-ITGlueResourceAccess.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('checklists', 'configurations', 'contacts', 'documents', 'document_folders', 'domains', 'locations', 'password_folders', 'passwords', 'ssl_certificates', 'flexible_assets')]
        [string]$ResourceType,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [Alias('resource_id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ResourceId,

        [Parameter(Mandatory = $false)]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('User', 'Group')]
        [string]$AccessorType,

        [Parameter(Mandatory = $false)]
        [int64]$AccessorId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/$([System.Uri]::EscapeDataString($ResourceType))/$([System.Uri]::EscapeDataString($ResourceId))/relationships/resource_accesses"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'ResourceType', 'ResourceId', 'Data', 'AccessorType', 'AccessorId'
        if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
        else {
            $Attributes = @{}
            if ($PSBoundParameters.ContainsKey('AccessorType')) { $Attributes['accessor-type'] = $AccessorType }
            if ($PSBoundParameters.ContainsKey('AccessorId')) { $Attributes['accessor-id'] = $AccessorId }
            if ($Attributes.Count -eq 0) { throw "[ $FunctionName ] - Define -Data or at least one of -AccessorType, -AccessorId" }
            $HasData = $true
            $RequestData = @{ type = 'resource-accesses'; attributes = $Attributes }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\ResourceAccesses\Set-ITGlueResourceAccess.ps1' 163
#Region '.\Public\UserMetrics\Get-ITGlueUserMetric.ps1' -1

function Get-ITGlueUserMetric {
<#
    .SYNOPSIS
        List all user metrics

    .DESCRIPTION
        The Get-ITGlueUserMetric cmdlet invokes the GET method of the /user_metrics endpoint (List all user metrics)

        Returns a list of the user metrics in your account.

        Example return value:

        {
          "data": [
            {
              "id": "23948",
              "type": "user-metrics",
              "attributes": {
                "user-id": 54,
                "organization-id": 226,
                "resource-type": "Active Directory",
                "created": 1,
                "viewed": 5,
                "edited": 1,
                "deleted": 0,
                "date": "2017-08-27"
              }
            },
            {
              "id": "23947",
              "type": "user-metrics",
              "attributes": {
                "user-id": 54,
                "organization-id": 226,
                "resource-type": "Configuration",
                "created": 2,
                "viewed": 24,
                "edited": 3,
                "deleted": 1,
                "date": "2017-08-27"
              }
            }
          ]
        }

    .PARAMETER FilterDate
        The specified string must be a date range and comma-separated as 'start_date, end_date'. The dates are UTC. Use '*' for unspecified 'start_date' or 'end_date'. Date ranges longer than a week may be disallowed for performance reasons.

        Notes: Comma separated values

    .PARAMETER FilterOrganizationId
        Notes: Comma separated values

    .PARAMETER FilterResourceType
        Notes: Comma separated values

    .PARAMETER FilterUserId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'id', 'created', 'viewed', 'edited', 'deleted', 'date'

        Allowed values:
        'id', '-id', 'created', '-created', 'viewed', '-viewed', 'edited', '-edited', 'deleted', '-deleted', 'date', '-date'

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueUserMetric

        Returns the result of the /user_metrics endpoint

    .EXAMPLE
        Get-ITGlueUserMetric -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /user_metrics endpoint

    .EXAMPLE
        Get-ITGlueUserMetric -AllResults

        Returns every item from the /user_metrics endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /user_metrics

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/UserMetrics/Get-ITGlueUserMetric.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$FilterDate,

        [Parameter(Mandatory = $false)]
        [int64]$FilterOrganizationId,

        [Parameter(Mandatory = $false)]
        [string]$FilterResourceType,

        [Parameter(Mandatory = $false)]
        [int64]$FilterUserId,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false)]
        [ValidateSet('id', '-id', 'created', '-created', 'viewed', '-viewed', 'edited', '-edited', 'deleted', '-deleted', 'date', '-date')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/user_metrics"
        $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterDate' = 'filter[date]'; 'FilterOrganizationId' = 'filter[organization_id]'; 'FilterResourceType' = 'filter[resource_type]'; 'FilterUserId' = 'filter[user_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\UserMetrics\Get-ITGlueUserMetric.ps1' 172
#Region '.\Public\Users\Get-ITGlueUser.ps1' -1

function Get-ITGlueUser {
<#
    .SYNOPSIS
        List all users / Retrieve a user

    .DESCRIPTION
        Parameter set [ List ] - The Get-ITGlueUser cmdlet invokes the GET method of the /users endpoint (List all users)

        Returns a list of the users in your account.

        Example return value:

        {
          "data": [
            {
              "id": "35",
              "type": "users",
              "attributes": {
                "first-name": "Carl",
                "last-name": "Beck",
                "role-name": "Editor",
                "email": "carl.beck@krakentechs.com",
                "avatar": "",
                "invitation-sent-at": "2016-10-12T21:15:00.000Z",
                "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-ip": 127.0.0.1,
                "last-sign-in-at": "2016-10-12T21:15:00.000Z",
                "last-sign-in-ip": 127.0.0.1,
                "reputation": 6543,
                "my-glue": false,
                "my-glue-account-id": null
              }
            },
            {
              "id": "36",
              "type": "users",
              "attributes": {
                "first-name": "Larry",
                "last-name": null,
                "role-name": "Creator",
                "email": "larry.watson@krakentechs.com",
                "avatar": "",
                "invitation-sent-at": "2016-10-12T21:15:00.000Z",
                "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-ip": 127.0.0.1,
                "last-sign-in-at": "2016-10-12T21:15:00.000Z",
                "last-sign-in-ip": 127.0.0.1,
                "reputation": 4927,
                "my-glue": false,
                "my-glue-account-id": null
              }
            },
            {
              "id": "37",
              "type": "users",
              "attributes": {
                "first-name": "Jackie",
                "last-name": "Tilds",
                "role-name": "Lite",
                "email": "jackie@happyfrog.itglue.com",
                "avatar": "",
                "invitation-sent-at": "2016-10-12T21:15:00.000Z",
                "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-at": "2016-10-12T21:15:00.000Z",
                "current-sign-in-ip": 127.0.0.1,
                "last-sign-in-at": "2016-10-12T21:15:00.000Z",
                "last-sign-in-ip": 127.0.0.1,
                "reputation": 4749,
                "my-glue": true,
                "my-glue-account-id": 2
              }
          }
        ]

        }

        Parameter set [ ById ] - The Get-ITGlueUser cmdlet invokes the GET method of the /users/{id} endpoint (Retrieve a user)

        Returns information about one user. When the 'check_authorization' parameter is provided, the response includes a 'resource-authorizations' attribute containing authorization status for the requested resource types. Example return value:

        {
          "data": {
            "id": "35",
            "type": "users",
            "attributes": {
              "first-name": "Carl",
              "last-name": "Beck",
              "role-name": "Editor",
              "email": "carl.beck@krakentechs.com",
              "avatar": "",
              "invitation-sent-at": "2016-10-12T21:15:00.000Z",
              "invitation-accepted-at": "2016-10-12T21:15:00.000Z",
              "current-sign-in-at": "2016-10-12T21:15:00.000Z",
              "current-sign-in-ip": 127.0.0.1,
              "last-sign-in-at": "2016-10-12T21:15:00.000Z",
              "last-sign-in-ip": 127.0.0.1,
              "reputation": 6543,
              "my-glue": true,
              "my-glue-account-id": 2,
              "resource-authorizations": {
                "document": true,
                "password": false
              },
            }
          }
        }

    .PARAMETER FilterEmail
        Notes: Comma separated values

    .PARAMETER FilterId
        Notes: Comma separated values

    .PARAMETER FilterName
        exact match only

        Notes: Comma separated values

    .PARAMETER FilterRoleName
        Notes: Comma separated values

    .PARAMETER FilterSalesforceId
        Notes: Comma separated values

    .PARAMETER PageNumber
        Defines the page number to return

    .PARAMETER PageSize
        Defines the number of items to return with each page

        The maximum page size is 1000

    .PARAMETER Sort
        Notes: To Invert order use -, eg: -name Comma separated values

        Allowed values: 'name', 'email', 'reputation', 'id', 'created_at', 'updated_at'

        Allowed values:
        'name', '-name', 'email', '-email', 'reputation', '-reputation', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at'

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER CheckAuthorization
        Comma-separated list of resource types to check authorization for

        (e.g., 'Document,Password,Configuration'). When provided, adds 'resource-authorizations'
        to the response with authorization status for each requested type.

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PageSize is not defined 1000 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Get-ITGlueUser

        Returns the result of the /users endpoint

    .EXAMPLE
        Get-ITGlueUser -PageNumber 2 -PageSize 10

        Returns the second page of 10 items from the /users endpoint

    .EXAMPLE
        Get-ITGlueUser -AllResults

        Returns every item from the /users endpoint by requesting every page of the results

    .EXAMPLE
        Get-ITGlueUser -Id 12345

        Returns the result of the /users/{id} endpoint

    .NOTES
        Endpoint : GET /users
        Endpoint : GET /users/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Users/Get-ITGlueUser.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterEmail,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [string]$FilterRoleName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$FilterSalesforceId,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PageNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, 1000)]
        [ValidateRange(1, 1000)]
        [int64]$PageSize,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateSet('name', '-name', 'email', '-email', 'reputation', '-reputation', 'id', '-id', 'created_at', '-created_at', 'updated_at', '-updated_at')]
        [string[]]$Sort,

        [Parameter(Mandatory = $false, ParameterSetName = 'ById')]
        [Alias('check_authorization')]
        [string]$CheckAuthorization,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/users/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id' -NameMap @{ 'CheckAuthorization' = 'check_authorization' }
            }
            default {
                $ResourceUri = "/users"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'FilterEmail' = 'filter[email]'; 'FilterId' = 'filter[id]'; 'FilterName' = 'filter[name]'; 'FilterRoleName' = 'filter[role_name]'; 'FilterSalesforceId' = 'filter[salesforce_id]'; 'PageNumber' = 'page[number]'; 'PageSize' = 'page[size]' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PageSize')) { $UriParameters['page[size]'] = 1000 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ITGlueRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Users\Get-ITGlueUser.ps1' 273
#Region '.\Public\Users\Set-ITGlueUser.ps1' -1

function Set-ITGlueUser {
<#
    .SYNOPSIS
        Bulk update multiple users / Update a user

    .DESCRIPTION
        Parameter set [ BulkUpdate ] - The Set-ITGlueUser cmdlet invokes the PATCH method of the /users endpoint (Bulk update multiple users)

        Updates multiple users in a single request with the 'Allow All Organizations' feature. This endpoint supports partial success, where some users can succeed while others fail.

        **Important:** This endpoint only supports updating the 'all_organizations' attribute.

        The request body must contain a JSON array, for example:

        {
          "data": [
            {
              "type": "users",
              "attributes": {
                "id": 123,
                "all-organizations": true
              }
            },
            {
              "type": "users",
              "attributes": {
                "id": 0,
                "all-organizations": true
              }
            },
            {
              "type": "users",
              "attributes": {
                "id": 456,
                "all-organizations": true
              }
            },
            {
              "type": "users",
              "attributes": {
                "id": 789,
                "all-organizations": false
              }
            },
            {
              "type": "users",
              "attributes": {
                "id": 999,
                "all-organizations": false
              }
            }
          ]
        }

        **Sample Response:**

        {
          "data": [
            {
              "id": "31",
              "type": "users",
              "attributes": {
                "first-name": "Rita",
                "last-name": "Waters",
                "name": "Rita Waters",
                "role-name": "Client",
                "email": "31_margie@hermiston.co.uk",
                "invitation-sent-at": "2025-09-27T09:08:30.369Z",
                "invitation-accepted-at": "2025-09-30T09:08:30.370Z",
                "current-sign-in-at": "2025-09-30T09:08:30.370Z",
                "current-sign-in-ip": "127.0.0.1",
                "last-sign-in-at": "2025-09-30T09:08:30.370Z",
                "last-sign-in-ip": "127.0.0.1",
                "reputation": 12345,
                "created-at": "2025-09-30T09:08:30.378Z",
                "updated-at": "2025-09-30T09:08:30.519Z",
                "my-glue-account-id": null,
                "salesforce-id": null,
                "all-organizations": true,
                "avatar": "",
                "my-glue": false,
                "role-id": 5
              },
              "relationships": {
              }
            }
          ],
          "meta": {
            "total-count": 5,
            "success-count": 1,
            "failure-count": 4,
            "status": "completed_with_failures",
            "failed-resources": [
              {
                "status": 404,
                "title": "Not found",
                "details": "Record not found",
                "source": {
                  "pointer": "id"
                },
                "id": 0
              },
              {
                "status": 403,
                "title": "Unauthorised resource access",
                "details": "Bulk operations are not permitted for MyGlue users",
                "source": {
                  "pointer": "id"
                },
                "id": 32
              },
              {
                "status": 403,
                "title": "Unauthorised resource access",
                "details": "Self-modification of organization access is forbidden",
                "source": {
                  "pointer": "id"
                },
                "id": 33
              },
              {
                "status": 403,
                "title": "Unauthorised resource access",
                "details": "Cannot modify users with higher role permissions",
                "source": {
                  "pointer": "id"
                },
                "id": 34
              }
            ]
          }
        }

        **Status Values:**

        - '"completed"': All users updated successfully
        - '"completed_with_failures"': Some users succeeded, others failed
        - '"failed"': All users failed to update

        Parameter set [ ById ] - The Set-ITGlueUser cmdlet invokes the PATCH method of the /users/{id} endpoint (Update a user)

        Updates the name or profile picture (avatar) of an existing user.

        The request body must contain a JSON object, for example:

        {
          "data": {
            "type": "users",
            "attributes": {
              "id": 36,
              "first-name": "Larry",
              "last-name": "Watson",
              "avatar": {
                "content": "R0lGODlhABAQAIAAAAAAAP///yH7BAEAAAAALAAAAAAEAABAAAIBRAA5",
                "file_name": "test_file_name_2"
            }
          }
        }

        This is a write function. It changes data in ITGlue. Use -WhatIf to see the request without sending it

    .PARAMETER Data
        Defines the data of the JSON:API request body. Accepts a hashtable, an object, or a JSON string

        The value is sent as the data property of the request body, such as @{ type = 'organizations'; attributes = @{ name = 'Example' } }. An object with a single data property & a JSON string are sent as is

        Body properties:
        - type (string) - users
        - attributes (object):
          - all_organizations (boolean) - Whether the user has access to all organizations. Requires administrator or manager with all_organizations permissions.
          - id (integer) - The ID of the user to update

    .PARAMETER Id
        Defines the ID of the item

    .PARAMETER Raw
        Returns the full API response (data, meta, links, & included) instead of only the data

    .EXAMPLE
        Set-ITGlueUser -Data @{} -WhatIf

        Shows the PATCH request to the /users endpoint without sending it

    .EXAMPLE
        Set-ITGlueUser -Id 12345 -Data @{} -WhatIf

        Shows the PATCH request to the /users/{id} endpoint without sending it

    .NOTES
        Endpoint : PATCH /users
        Endpoint : PATCH /users/{id}

    .LINK
        https://celerium.github.io/Celerium.ITGlue/site/Users/Set-ITGlueUser.html
#>

    [CmdletBinding(DefaultParameterSetName = 'BulkUpdate', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'BulkUpdate')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ById')]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/users/$([System.Uri]::EscapeDataString($Id))"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Id', 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
            default {
                $ResourceUri = "/users"
                $UriParameters = Get-ITGlueUriParameter -BoundParameter $PSBoundParameters -Exclude 'Data'
                if ($PSBoundParameters.ContainsKey('Data')) { $HasData = $true; $RequestData = $Data }
            }
        }

        $InvokeParams = @{
            Method      = 'PATCH'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PATCH)")) {
            return Invoke-ITGlueRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\Users\Set-ITGlueUser.ps1' 257

