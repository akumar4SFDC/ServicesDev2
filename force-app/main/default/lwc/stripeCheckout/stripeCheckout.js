import { LightningElement, track } from 'lwc';
import createCheckoutSession from '@salesforce/apex/StripeCheckoutController.createCheckoutSession';

export default class StripeCheckout extends LightningElement {
    @track amount = 50; // default $50

    handleChange(event) {
        this.amount = event.target.value;
    }

    handlePayment() {
        createCheckoutSession({ amount: this.amount })
            .then((checkoutUrl) => {
                if (checkoutUrl) {
                    // Redirect to Stripe Checkout
                    window.location.href = checkoutUrl;
                } else {
                    alert('Error: No checkout URL returned');
                }
            })
            .catch((error) => {
                console.error('Payment error: ', error);
                alert('Something went wrong: ' + JSON.stringify(error));
            });
    }
}