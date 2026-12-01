enum ActivityQuery {
    static let graphQL = """
    query {
      viewer {
        pullRequests(first: 10, states: OPEN, orderBy: {field: UPDATED_AT, direction: DESC}) {
          nodes {
            number title url updatedAt reviewDecision
            repository { name }
            commits(last: 1) { nodes { commit { statusCheckRollup { state } } } }
          }
        }
      }
      search(query: "is:open is:pr review-requested:@me archived:false", type: ISSUE, first: 10) {
        nodes { ... on PullRequest { number title url updatedAt repository { name } author { login } } }
      }
    }
    """
}
