#' @title Make a Markdown File into a Table
#' 
#' @description Accepts one markdown file (i.e., "md" file extension) and returns its content as a table. Nested heading structure in markdown file--as defined by hashtags / pounds signs (#)--is identified and preserved as columns in the resulting tabular format. Each line of non-heading content in the file is preserved in the right-most column of one row of the table.
#'
#' @param file (character/url connection) name and file path of markdown file to transform into a table or a connection object to a URL of a markdown file (see `?url` for more details)
#' 
#' @return (dataframe) table with one additional column than there are heading levels in the document (e.g., if first and second level headings are in the document, the resulting table will have three columns) and one row per line of non-heading content in the markdown file.
#' 
#' @importFrom magrittr %>%
#' @importFrom magrittr %<>%
#' @export
#' 
#' @examples
#' \dontrun{
#' # Identify URL to the NEWS.md file in `supportR` GitHub repo
#' md_cxn <- url("https://raw.githubusercontent.com/njlyon0/supportR/main/NEWS.md")
#' 
#' # Transform it into a table
#' md_df <- supportR::tabularize_md(file = md_cxn)
#' 
#' # Close connection (just good housekeeping to do so)
#' close(md_cxn)
#' 
#' # Check out the table format
#' str(md_df)
#' }
#' 
tabularize_md <- function(file = NULL){
  # Handle no visible bindings note
  . <- code <- info <- level <- text <- type <- NULL
  
  # Error checks for file input
  if(is.null(file) || length(file) != 1)
    stop("'file' must be specified and refer to a single markdown file")
  
  # Handle URL/connection possibility
  if(methods::is(object = file, class2 = "url") == TRUE &
     methods::is(object = file, class2 = "connection") == TRUE){
    
    # Handle non-URL inputs
  } else {
    # If not URL/connection, file needs to be provided as a character
    if(is.character(file) != TRUE)
      stop("'file' must be specified as a character")
    
    # Error out for non-markdown file types
    if(tolower(x = tools::file_ext(x = file)) %in% c("md") != TRUE)
      stop("'file' must be a markdown file (with the 'md' file extension)")
  }
  
  # Read in specified markdown file
  md_v0 <- readLines(con = file)

  # Identify lines inside of code blocks
  in_code <- rep(x = FALSE, times = length(md_v0))
  code_now <- FALSE
  for(k in seq_along(md_v0)){

    # The opening/closing line of a code block is part of that code block
    if(stringr::str_detect(string = md_v0[k], pattern = "^\\s{0,3}(```|~~~)") == TRUE){
      in_code[k] <- TRUE
      code_now <- !code_now
    } else {
      in_code[k] <- code_now
    }
  }

  # Identify empty entries (i.e., blank lines in markdown file)
  not_empty <- nchar(trimws(x = md_v0)) != 0

  # Make into a simple dataframe without the empty entries
  md_v2 <- data.frame("text" = md_v0[not_empty], "code" = in_code[not_empty])

  # Do preparatory wrangling
  md_v3 <- md_v2 %>%
    # Count number of leading hashtags in each row (i.e., the heading level)
    dplyr::mutate(level = stringr::str_count(string = stringr::str_extract(string = text,
      pattern = "^\\s{0,3}#{1,6}(?=\\s)"), pattern = "#"),
      .before = dplyr::everything()) %>%
    # Lines inside of code blocks are not headings
    dplyr::mutate(level = ifelse(test = (code == TRUE), yes = NA, no = level)) %>%
    # Remove leading hashtags from heading text
    dplyr::mutate(text = ifelse(test = is.na(level), yes = text,
      no = gsub(pattern = "^\\s{0,3}#{1,6}\\s*", replacement = "", x = text))) %>%
    # Remove leading/trailing white space
    dplyr::mutate(text = trimws(x = text)) %>%
    # Coerce non-headings to an artificially high number
    dplyr::mutate(level = ifelse(test = is.na(level), yes = 999, no = level)) %>%
    # Separate headings versus non-heading content
    dplyr::mutate(type = ifelse(test = (level < 999), yes = "heading", no = "content"),
      .before = text) %>%
    # Combine level and type
    dplyr::mutate(info = ifelse(test = (type == "heading"),
        yes = paste0(type, "_", level), no = type),
      .before = dplyr::everything())

  # Identify all heading levels found in the provided markdown file (from highest to lowest)
  found_levels <- sort(unique(md_v3$level[md_v3$type == "heading"]))

  # Duplicate the data to avoid mistakes
  md_v4 <- md_v3

  # Define a placeholder that marks where a higher-level heading starts a new section
  reset_mark <- "supportR_tabularize_md_reset"

  # Loop across heading levels to identify header nesting structure
  for(this_level in found_levels){

    # Identify the heading type and the column name for this level
    head <- paste0("heading_", this_level)
    lvl <- paste0("level_", this_level)

    # Actually do header structure identification
    md_v4 %<>%
      # Pull this level of heading into its own column with only its text or nothing
      ## Higher-level headings get a placeholder so lower-level headings don't continue into a new section
      dplyr::mutate(lvl = ifelse(test = (info == head), yes = text,
        no = ifelse(test = (type == "heading" & level < this_level), yes = reset_mark, no = NA))) %>%
      # Fill down
      tidyr::fill(lvl, .direction = "down") %>%
      # Replace the placeholder with NA
      dplyr::mutate(lvl = ifelse(test = (lvl == reset_mark), yes = NA, no = lvl)) %>%
      # Rename this new column more specifically
      supportR::safe_rename(data = ., bad_names = "lvl", good_names = lvl)

  } # Close loop

  # Final parsing
  md_v5 <- md_v4 %>%
    # Move text column after everything
    dplyr::relocate(text, .after = dplyr::everything()) %>%
    # Filter out any rows where the 'info' is anything other than content
    ## All other info is now duplicated into level-specific columns
    dplyr::filter(info == "content") %>%
    # Ditch columns that are no longer needed
    dplyr::select(-info, -type, -level, -code)

  # Return this 'tabularized' markdown file
  return(md_v5) }
