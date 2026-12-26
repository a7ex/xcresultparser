import NestedSuitesRepro
import Testing

// Reproduces issue #77: test cases in suites nested two or more levels deep were missing
// from the JUnit output, while the suite counts still included them.
// `directPass` sits one level deep and was always reported; everything below `Inner` was not.
@Suite("Outer", .serialized)
struct OuterTests {
    @Test
    func directPass() {
        #expect(add(1, 1) == 2)
    }
}

extension OuterTests {
    @Suite("Inner")
    struct InnerTests {
        @Test
        func fails() {
            #expect(add(1, 1) == 3)
        }

        @Test(arguments: [false, true])
        func param(flag: Bool) {
            #expect(flag == flag)
        }

        @Test(.disabled("Skipped on purpose, to check skipped rows in nested suites"))
        func skipped() {}
    }
}

extension OuterTests.InnerTests {
    @Suite("Innermost")
    struct InnermostTests {
        @Test
        func deepPass() {
            #expect(add(2, 2) == 4)
        }
    }
}
