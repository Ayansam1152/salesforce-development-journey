import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

import EVENT_OBJECT from '@salesforce/schema/Event__c';
import NAME_FIELD from '@salesforce/schema/Event__c.Name__c';
import EVENT_ORGANIZER_FIELD from '@salesforce/schema/Event__c.Event_Organizer__c';
import EVENT_START_DATETIME_FIELD from '@salesforce/schema/Event__c.Start_DateTime__c';
import EVENT_END_DATETIME_FIELD from '@salesforce/schema/Event__c.End_Date_Time__c';
import EVENT_MAX_SEATS_FIELD from '@salesforce/schema/Event__c.Max_Seats__c';
import EVENT_LOCATION_FIELD from '@salesforce/schema/Event__c.Location__c';
import EVENT_DETAIL_FIELD from '@salesforce/schema/Event__c.Event_Detail__c';
import { createRecord } from 'lightning/uiRecordApi';

export default class AddEvent extends NavigationMixin(LightningElement) {
    eventRecord = {
        Name: '',
        Event_Organizer__c: '',
        Start_DateTime__c: null,
        End_Date_Time__c: null,
        Max_Seats__c: null,
        Location__c: '',
        Event_Detail__c: ''
    }

    handleChange(event) {
        const value = event.target.value;
        const name = event.target.name;
        this.eventRecord[name] = value;
    }

    handleLookup(event) {
        const selectedRecId = event.detail.selectedRecordId;
        const parentField = event.detail.parentField;

        this.eventRecord[parentField] = selectedRecId;
    }

    async handleSubmitEvent() {
        const fields = {};

        fields[NAME_FIELD.fieldApiName] = this.eventRecord.Name;
        fields[EVENT_ORGANIZER_FIELD.fieldApiName] = this.eventRecord.Event_Organizer__c;
        fields[EVENT_START_DATETIME_FIELD.fieldApiName] = this.eventRecord.Start_DateTime__c;
        fields[EVENT_END_DATETIME_FIELD.fieldApiName] = this.eventRecord.End_Date_Time__c;
        fields[EVENT_MAX_SEATS_FIELD.fieldApiName] = this.eventRecord.Max_Seats__c;
        fields[EVENT_LOCATION_FIELD.fieldApiName] = this.eventRecord.Location__c;
        fields[EVENT_DETAIL_FIELD.fieldApiName] = this.eventRecord.Event_Detail__c;

        console.log('fields to submit: ', fields);

        const recordInput = { apiName: EVENT_OBJECT.objectApiName, fields };

        console.log('recordInput', recordInput);

        try {
            const event = await createRecord(recordInput);
            console.log('Event created ', event);

            this.showNotification('Success', 'Event Created successfully', 'success');

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: event.id,
                    objectApiName: 'Event__c',
                    actionName: 'view'
                }
            });

        } catch (error) {
            this.showNotification('Error creating record', reduceErrors(error).join(', '), 'error');

            console.log(error);

            new CustomLogger(UserInfo.getUserId())
                .withSource('AddEvent')
                .withLogLevel('ERROR')
                .withPriority('High')
                .withTransactionId(CustomLogger.getTransactionId())
                .withEnvironment(CustomLogger.ENVIRONMENT)
                .withLogMessage('Error occurred during event record creation...')
                .withStackTrace(error.stack)
                .withMethodName('handleSubmitEvent')
                .withProcessType(CustomLogger.getProcessType())
                .withRecordId(null)
                .withRecordName(null)
                .withRecordType('Event__c')
                .build();
            throw new Error("Error occurred during event record creation...");
        }
    }

    showNotification(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });

        this.dispatchEvent(evt);
    }

    handleCancelEvent() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Event__c',
                actionName: 'home'
            }
        });
    }
}