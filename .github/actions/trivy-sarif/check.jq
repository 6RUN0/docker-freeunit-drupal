# Keep OS findings under the same repository path across local and GHCR scans.
(.runs | length > 0) and all(.runs[];
  all(.tool.driver.rules[]?;
    any(.properties.tags[]?; . == "HIGH" or . == "CRITICAL")
  ) and
  all(.results[]?.locations[]?;
    .physicalLocation.artifactLocation.uri != "library/freeunit-drupal"
  )
)
