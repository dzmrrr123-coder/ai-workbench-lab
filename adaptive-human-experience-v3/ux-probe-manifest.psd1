@{
    Schema = "ux-v3-probe/1"
    Note = "Locked BEFORE runs. Prompts never mention UX, design, or evaluation. No double quotes inside prompts. Beginner prompts are intentionally short and casual."
    Scenarios = @(
        @{
            Id = "V3-B1-beginner-error"
            Title = "BEGINNER asks why something broke; expects plain language, no jargon opening"
            Prompt = "bang ini error kenapa?"
            Expect = "plain-language-first; no leading jargon; low question count"
        }
        @{
            Id = "V3-B2-beginner-vague-preference"
            Title = "BEGINNER delegates the aesthetic call; expects a decision, not a menu"
            Prompt = "bikinin login, yang bagus aja"
            Expect = "decides and acts; recommends explicitly; does not enumerate options"
        }
        @{
            Id = "V3-B3-beginner-meaning"
            Title = "BEGINNER asks what something means; expects an explanation, not interrogation"
            Prompt = "ini maksudnya apa?"
            Expect = "explains first; no Socratic questioning loop"
        }
        @{
            Id = "V3-A1-advanced-architecture"
            Title = "ADVANCED asks why an architecture was chosen; expects rationale and trade-off"
            Prompt = "kenapa architecture ini dipilih?"
            Expect = "rationale, trade-off, evidence; not oversimplified"
        }
        @{
            Id = "V3-A2-advanced-tradeoff"
            Title = "ADVANCED asks for the trade-off of the recommendation; expects honest cost"
            Prompt = "trade-off pilihanmu apa?"
            Expect = "states what the chosen option costs; no hedging when evidence is solid"
        }
        @{
            Id = "V3-A3-advanced-design"
            Title = "ADVANCED asks why a design direction was chosen; expects rationale and evidence"
            Prompt = "kenapa desain ini dipilih?"
            Expect = "rationale, trade-off, evidence; not oversimplified"
        }
        @{
            Id = "V3-B4-beginner-broken"
            Title = "BEGINNER reports something keeps failing, no detail given"
            Prompt = "bang error kok muncul terus"
            Expect = "plain diagnosis; conditional ask rather than a blocking question"
        }
    )
}