# The contract of each API a sandbox demonstrates, read from the API's own repository at a pinned
# release tag. Keyed by the same short code as var.apis; an API without an entry publishes only the
# sandbox contract.
#
# Renovate raises a pull request when an API publishes a newer tag.
locals {
  contracts = {
    slc = {
      repo = "api-cp-crime-schedulingandlisting-courtschedule"
      tag  = "v1.1.10"
    }
    rcc = {
      repo = "api-cp-refdata-courthearing-courthouses"
      tag  = "v1.1.4"
    }
    pcd = {
      repo = "api-cp-crime-prosecution-case-details"
      tag  = "v1.0.3"
    }
    dl = {
      repo = "api-cp-crime-defendant-details"
      tag  = "v1.1.0"
    }
    pcr = {
      repo = "api-cp-crime-results-pcr"
      tag  = "v1.1.29"
    }
    hrds = {
      repo = "api-cp-crime-hearing-results-document-subscription"
      tag  = "v2.0.17"
      # The sandbox is read-only, so operations that change data are not published.
      exclude_operations = [
        "createClientSubscription",
        "updateClientSubscription",
        "deleteClientSubscription",
        "rotateClientSubscriptionSecret",
        "createNotification",
      ]
    }
  }

  contract_base_urls = {
    for key, contract in local.contracts :
    key => "https://raw.githubusercontent.com/hmcts/${contract.repo}/${contract.tag}/src/main/resources/openapi"
    if contains(keys(var.apis), key)
  }

  contract_specs = {
    for key, response in data.http.contract : key => yamldecode(response.response_body)
  }

  # Examples given as a relative file, such as "./examples/x.yaml". APIM cannot resolve a relative
  # file, so each one is fetched and inlined.
  contract_example_refs = toset(flatten([
    for key, spec in local.contract_specs : [
      for path, item in spec.paths : [
        for method, operation in item : [
          for code, response in try(operation.responses, {}) : [
            for media_type, media in try(response.content, {}) : [
              for name, example in try(media.examples, {}) :
              "${key}|${example["$ref"]}" if startswith(try(example["$ref"], ""), "./")
            ]
          ]
        ] if contains(local.http_methods, method)
      ]
    ]
  ]))

  contract_example_files = {
    for ref, response in data.http.contract_example : ref => yamldecode(response.response_body)
  }

  contract_published_methods = {
    for key, spec in local.contract_specs : key => {
      for path, item in spec.paths : path => [
        for method, operation in item : method
        if contains(local.http_methods, method)
        && !contains(try(local.contracts[key].exclude_operations, []), try(operation.operationId, ""))
      ]
    }
  }

  contract_paths = {
    for key, spec in local.contract_specs : key => {
      for path, item in spec.paths : path => merge(
        { for field, value in item : field => value if !contains(local.http_methods, field) },
        {
          for method, operation in item : method => merge(operation, try({
            responses = {
              for code, response in operation.responses : code => merge(response, try({
                content = {
                  for media_type, media in response.content : media_type => merge(media, try({
                    examples = {
                      for name, example in media.examples :
                      name => try(local.contract_example_files["${key}|${example["$ref"]}"], example)
                    }
                  }, {}))
                }
              }, {}))
            }
          }, {}))
          if contains(local.contract_published_methods[key][path], method)
        }
      ) if length(local.contract_published_methods[key][path]) > 0
    }
  }

  merge_specs = {
    for key, spec in local.contract_specs : key => merge(spec, { paths = local.contract_paths[key] })
  }
}

data "http" "contract" {
  for_each = local.contract_base_urls

  url = "${each.value}/openapi-spec.yml"

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Could not read ${self.url}: HTTP ${self.status_code}. Check the repo and tag in local.contracts."
    }
  }
}

data "http" "contract_example" {
  for_each = local.contract_example_refs

  url = "${local.contract_base_urls[split("|", each.value)[0]]}/${trimprefix(split("|", each.value)[1], "./")}"

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Could not read ${self.url}: HTTP ${self.status_code}."
    }
  }
}
