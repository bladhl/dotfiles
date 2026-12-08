return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ltex = {
          filetypes = { "latex", "tex", "bib" },
          cmd_env = {
            JAVA_TOOL_OPTIONS = "-Djdk.xml.totalEntitySizeLimit=700000",
          },
          settings = {
            -- ltex = { language = "en-GB" },
            ltex = { language = "auto" },
          },
        },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        harper_ls = {
          settings = {
            ["harper-ls"] = {
              dialect = "British",
              linters = {
                SpellCheck = true,
                SpelledNumbers = false,
                AnA = true,
                SentenceCapitalization = true,
                UnclosedQuotes = true,
                WrongQuotes = false,
                LongSentences = true,
                RepeatedWords = true,
                Spaces = true,
                Matcher = true,
                CorrectNumberSuffix = true,
              },
              diagnosticSeverity = "hint",
            },
          },
        },
      },
    },
  },
}
