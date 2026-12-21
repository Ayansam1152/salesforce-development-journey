import { api, LightningElement } from 'lwc';

export default class LwcRecordList extends LightningElement {
    @api record;
    @api iconName = "standard:account";
    @api parentField;

    handleSelect(event) {
        var selectedEvent = new CustomEvent('select', {
            detail: {
                selRec: this.record,
                parent: this.parentField
            }
        });

        this.dispatchEvent(selectedEvent);
    }

    handleRemove(event) {
        var selectedEvent = new CustomEvent('select', {
            detail: {
                selRec: undefined,
                parent: this.parentField
            }
        });

        this.dispatchEvent(selectedEvent);
    }
}