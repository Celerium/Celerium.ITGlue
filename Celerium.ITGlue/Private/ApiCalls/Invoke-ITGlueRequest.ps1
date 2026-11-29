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
