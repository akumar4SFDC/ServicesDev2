// checkoutForm.js
import { LightningElement } from 'lwc';
import createCheckoutSession from '@salesforce/apex/StripeCheckoutController.createCheckoutSession';

export default class CheckoutForm extends LightningElement {
    async handleCheckout() {
        try {
            const checkoutUrl = await createCheckoutSession({ amount: 50 }); // $50.00
            window.location.assign(checkoutUrl); // <-- use the URL directly
        } catch (e) {
            console.error('Checkout error:', e);
            alert('Failed to create checkout session. See console for details.');
        }
    }
}