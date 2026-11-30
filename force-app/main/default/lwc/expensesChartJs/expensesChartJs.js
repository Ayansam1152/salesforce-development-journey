import { LightningElement, api } from 'lwc';
import chartjs from '@salesforce/resourceUrl/chartJs';
import { loadScript } from 'lightning/platformResourceLoader';
import getExpenseGroupByType from '@salesforce/apex/ExpenseController.getExpenseGroupByType';
/**
 * When using this component in an LWR site, please import the below custom implementation of 'loadScript' module
 * instead of the one from 'lightning/platformResourceLoader'
 *
 * import { loadScript } from 'c/resourceLoader';
 *
 * This workaround is implemented to get around a limitation of the Lightning Locker library in LWR sites.
 * Read more about it in the "Lightning Locker Limitations" section of the documentation
 * https://developer.salesforce.com/docs/atlas.en-us.exp_cloud_lwr.meta/exp_cloud_lwr/template_limitations.htm
 */

const generateRandomNumber = () => {
    return Math.round(Math.random() * 100);
};

export default class ExpensesChartJs extends LightningElement {
    error;
    chart;
    chartjsInitialized = false;

    @api endDate;
    @api startDate

    config = {
        type: 'doughnut',
        data: {},
        options: {
            responsive: false,
            plugins: {
                legend: {
                    position: 'right'
                }
            },
            animation: {
                animateScale: true,
                animateRotate: true
            }
        }
    };

    async renderedCallback() {
        if (this.chartjsInitialized) {
            return;
        }
        this.chartjsInitialized = true;

        let data = {
            datasets: [
                {
                    data: [], // amount
                    backgroundColor: [],
                    label: 'Dataset 1'
                }
            ],
            labels: [] // expense type
        }

        try {
            await loadScript(this, chartjs);

            let result = await getExpenseGroupByType({
                startDate: this.startDate,
                endDate: this.endDate
            });

            result.forEach(expense => {
                data.datasets[0].data.push(expense.totalAmount);
                data.labels.push(expense.Expense_Type__c);
                data.datasets[0].backgroundColor.push(this.getRandomColor());
            });

            this.config.data = data;
            const canvas = document.createElement('canvas');
            this.template.querySelector('div.chart').appendChild(canvas);
            const ctx = canvas.getContext('2d');
            this.chart = new window.Chart(ctx, this.config);
        } catch (error) {
            this.error = error;
        }
    }

    getRandomColor() {
        let letters = '0123456789ABCDEF';
        let color = '#';
        for (let i = 0; i < 6; i++) {
            color += letters[Math.floor(Math.random() * 16)];
        }
        return color;
    }
}
