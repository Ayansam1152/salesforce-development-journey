import { api, LightningElement } from 'lwc';

const DEBOUNCE_DELAY = 300;

export default class LwcSearchComponent extends LightningElement {
    searchKeyword;
    @api searchLabel;
    @api isRequired = false;
    _debounceTimer;

    handleInputChange(event) {
        const searchKey = event.target.value;

        if (this._debounceTimer) {
            clearTimeout(this._debounceTimer);
        }

        // when user clear the input 
        if (!searchKey.length) {
            this.dispatchSearchEvent('');
            return;
        }

        this._debounceTimer = setTimeout(() => {
            this.dispatchSearchEvent(searchKey);
        }, DEBOUNCE_DELAY);
    }


    dispatchSearchEvent(searchKey) {
        const searchEvent = new CustomEvent('search', { detail: searchKey });
        this.dispatchEvent(searchEvent);
    }

    disconnectedCallback() {
        if(this._debounceTimer)
        {
            clearTimeout(this._debounceTimer);
        }
    }
}
