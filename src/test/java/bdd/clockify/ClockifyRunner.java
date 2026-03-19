package clockify;

import com.intuit.karate.junit5.Karate;

public class ClockifyRunner {

    @Karate.Test
    Karate testAll() {
        return Karate.run().relativeTo(getClass()).tags("@smoke", "@create", "@read", "@update", "@delete");
    }

    @Karate.Test
    Karate testSmoke() {
        return Karate.run().relativeTo(getClass()).tags("@smoke");
    }

    @Karate.Test
    Karate testCreate() {
        return Karate.run().relativeTo(getClass()).tags("@create");
    }

    @Karate.Test
    Karate testRead() {
        return Karate.run().relativeTo(getClass()).tags("@read");
    }

    @Karate.Test
    Karate testUpdate() {
        return Karate.run().relativeTo(getClass()).tags("@update");
    }

    @Karate.Test
    Karate testDelete() {
        return Karate.run().relativeTo(getClass()).tags("@delete");
    }

    @Karate.Test
    Karate testDataDriven() {
        return Karate.run().relativeTo(getClass()).tags("@data-driven");
    }

    @Karate.Test
    Karate testErrorHandling() {
        return Karate.run().relativeTo(getClass()).tags("@error-handling");
    }

}
