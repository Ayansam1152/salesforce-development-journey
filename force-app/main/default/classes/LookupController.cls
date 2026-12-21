public with sharing class LookupController {
    
    @auraEnabled(cacheable=true)
    public static String searchRecords(String searchKey, String objectApiName, String fieldApiName){
        String searchKeywords = searchKey+'*';
        String returningQuery = objectApiName+' ( Id, '+fieldApiName+')';
        
        String query = 'FIND :searchKeywords IN ALL FIELDS RETURNING '+returningQuery+' LIMIT 2000';
        
        List<List<Object>> sObjectList = Search.query(query);
        
        return JSON.serialize(sObjectList);
    }
}