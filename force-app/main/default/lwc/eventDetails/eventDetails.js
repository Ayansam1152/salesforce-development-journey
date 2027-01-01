import { api, LightningElement } from 'lwc';
import getSpeakers from '@salesforce/apex/EventSpeakerController.getSpeakers';
import getLocationDetails from '@salesforce/apex/EventSpeakerController.getLocationDetails';
import getAttendees from '@salesforce/apex/EventSpeakerController.getAttendees';


const COLS = [
    {
        label: "Name", fieldName: 'recordUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_self'
        }
    },
    { label: "Email", fieldName: "Email", type: "email" },
    { label: "Phone", fieldName: "Phone", type: "phone" },
    { label: "Company Name", fieldName: "CompanyName" }
];

const COLUMNSATTENDEE = [
    {
        label: "Name", fieldName: 'recordUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_self'
        }
    },
    { label: "Email", fieldName: "Email", type: "email" },
    { label: "Location", fieldName: "Location" },
    { label: "Company Name", fieldName: "CompanyName" }
];

export default class EventDetails extends LightningElement {
    @api recordId;
    columns = COLS;
    columnsAttendee = COLUMNSATTENDEE;
    speakerList;
    attendeeList;
    errors;
    eventRec;

    handleSpeakerActive() {
        getSpeakers({
            eventId: this.recordId
        }).then((result) => {
            console.log('result', result);

            result.forEach(speaker => {
                speaker.Name = speaker.Speaker__r.Name,
                    speaker.Email = speaker.Speaker__r.Email__c,
                    speaker.Phone = speaker.Speaker__r.Phone__c,
                    speaker.CompanyName = speaker.Speaker__r.Company__c,
                    speaker.recordUrl = '/' + speaker.Speaker__c
            });
            this.speakerList = result;
            this.errors = undefined;
        }).catch((error) => {
            this.errors = error;
            this.speakerList = undefined;
        });
    }

    handleLocationDetails() {
        getLocationDetails({
            eventId: this.recordId
        }).then((result) => {
            console.log('result', result);

            if (result.Location__c) {
                this.eventRec = result;
            }
            else {
                this.eventRec = undefined;
            }

            console.log('eventRec', this.eventRec);

            this.errors = undefined;
        }).catch((error) => {
            this.errors = error;
            this.eventRec = undefined;
        });
    }

    handleAttendeeDetails() {
        getAttendees({
            eventId: this.recordId
        }).then((result) => {
            result.forEach(attendee => {
                attendee.Name = attendee.Attendee__r.Name,
                    attendee.Email = attendee.Attendee__r.Email__c,
                    attendee.CompanyName = attendee.Attendee__r.Company__c,
                    // Generate attendee record URL
                    attendee.recordUrl = '/' + attendee.Attendee__c

                if (attendee.Attendee__r.Location__c) {

                    attendee.Location = attendee.Attendee__r.Location__r.Name;
                }
                else {
                    attendee.Location = "Preferred Not to Say";
                }
            });

            console.log('result', result);

            this.attendeeList = result;
            this.errors = undefined;
        }).catch((error) => {
            this.errors = error;
            this.attendeeList = undefined;
        });
    }

}