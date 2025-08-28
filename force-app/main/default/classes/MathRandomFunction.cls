global class MathRandomFunction {

    @InvocableMethod(label='Return Math.random()' description='')
    global static List <RandomResult> MathRandom() {

        List<RandomResult> results = new List<RandomResult>();
        RandomResult result = new RandomResult();
        results.add (result);
        return results;
    }

    global class RandomResult {
        @InvocableVariable(label='Math.random result' required=true)
        global Double result;
        
        global RandomResult() {
            result = Math.random();
        }
    }

    global static void test() {
        List<RandomResult> r3 = MathRandom();
    }
}