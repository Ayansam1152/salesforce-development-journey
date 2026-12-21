import searchRecords from '@salesforce/apex/LookupController.searchRecords';
import { LightningElement, api } from 'lwc';

export default class CustomLWCLookup extends LightningElement {
    @api label = 'Account';
    @api objectApiName = 'Account';
    @api fieldApiName = 'Name';
    @api iconName = 'standard:account';
    @api parentField = 'AccountId';

    records;
    selectedRecord;

    // Handle the search event from the child component
    handleSearch(event) {
        var searchKey = event.detail;

        searchRecords({
            searchKey: searchKey,
            objectApiName: this.objectApiName,
            fieldApiName: this.fieldApiName
        }).then((result) => {
            if (result) {
                let parseResponse = JSON.parse(result);
                console.log('Parsed Response:', parseResponse);
                let searchRecordList = parseResponse[0];

                for (let i = 0; i < searchRecordList.length; i++) {
                    let record = searchRecordList[i];
                    console.log('Inside search list Record:', record);
                    record.Name = record[this.fieldApiName];
                }
                this.records = searchRecordList;
            }
        }).catch(error => {
            console.error('Error in searchRecords:', error);
        });
    }

    handleSelect(event) {
        var selectedVal = event.detail.selRec;
        this.selectedRecord = selectedVal;

        console.log('clicked selected value ', this.selectedRecord);

        let finalRecEvent = new CustomEvent('select', {
            detail: {
                selectedRecordId: this.selectedRecord.Id, parentField: this.parentField
            }
        });

        this.dispatchEvent(finalRecEvent);
    }

    handleRemove(event) {
        var selectedVal = event.detail.selRec;
        this.selectedRecord = selectedVal;

        let finalRecEvent = new CustomEvent('select', {
            detail: {
                selectedRecordId: undefined, parentField: this.parentField
            }
        });

        this.dispatchEvent(finalRecEvent);
    }
}