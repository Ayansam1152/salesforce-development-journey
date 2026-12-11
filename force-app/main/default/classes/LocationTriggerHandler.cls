public with sharing class LocationTriggerHandler {
    @future(callout=true)
    public static void verifyAddress(String recordId){
        Location__c loc = [Select Id, Name, Street__c, City__c, State__c, Postal_Code__c, Country__c, Verified__c from Location__c  where Id = :recordId limit 1];
        
        // Call the external API to verify the address
        //https://international-street.api.smarty.com/verify?key=21102174564513388&country=India&address1=Gaur%20City%202&locality=Noida&administrative_area=Uttar%20Pradesh&postal_code=201318&geocode=true
        HttpRequest req = new HttpRequest();
        String baseUrl ='https://international-street.api.smarty.com/verify?auth-id=128ece18-541e-b84a-8646-11f770ad04a8&auth-token=TKfZfRoA2nXyH3xETIOJ';
        
        baseUrl += '&country=' +
            EncodingUtil.urlEncode(loc.Country__c, 'UTF-8');
        
        baseUrl += '&address1=' +
            EncodingUtil.urlEncode(loc.Street__c, 'UTF-8');
        
        baseUrl += '&locality=' +
            EncodingUtil.urlEncode(loc.City__c, 'UTF-8');
        
        baseUrl += '&administrative_area=' +
            EncodingUtil.urlEncode(loc.State__c, 'UTF-8');
        
        baseUrl += '&postal_code=' +
            EncodingUtil.urlEncode(loc.Postal_Code__c, 'UTF-8');
        req.setEndpoint(baseUrl);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');
        
        System.debug('url-- '+baseUrl);
        
        Http http =  new Http();
        
        try {
            HttpResponse res = http.send(req);
            
            //System.debug('Response from API: ' + res.getBody());
            //System.debug('Response Status Code: ' + res.getStatusCode());
            
            if(res.getStatusCode() == 200 && res.getBody().length() > 0){
                // Parse the response and update the Location record
                List<Object> responseList = (List<Object>) JSON.deserializeUntyped(res.getBody());
                System.debug('Response from API: ' + responseList);
                
                if(!responseList.isEmpty())
                {
                    Map<String, Object> responseMap = (Map<String,Object>) responseList[0];
                    System.debug('Response Map: ' + responseMap);
                    Map<String, Object> analysisMap = (Map<String,Object>) responseMap.get('analysis');
                    System.debug('Analysis Map: ' + analysisMap);
                    String verificationStatus = (String) analysisMap.get('verification_status');
                    System.debug('Verification Status: ' + verificationStatus);
                    
                    if(verificationStatus != 'None')
                    {
                        loc.Verified__c = true;
                    }
                    else
                    {
                        loc.Verified__c = false;
                    }

                    update loc;
                }
                
            }
        } catch(Exception e){
            new CustomLogger(UserInfo.getUserId())
                .withSource('LocationTriggerHandler')
                .withLogLevel('ERROR')
                .withPriority('High')
                .withTransactionId(CustomLogger.getTransactionId())
                .withEnvironment(CustomLogger.ENVIRONMENT)
                .withLogMessage('Error occurred while verifying address for Location record')
                .withStackTrace(e.getMessage())
                .withMethodName('verifyAddress')
                .withProcessType(CustomLogger.getProcessType())
                .withRecordId(loc.Id)
                .withRecordName(loc.Name)
                .withRecordType('Location__c')
                .withAdditionalDetails(JSON.serializePretty(loc))
                .build();
        }
    }
    
}