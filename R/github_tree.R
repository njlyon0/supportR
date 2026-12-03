#' @title Create File Tree of a GitHub Repository
#' 
#' @description Recursively identifies all files in a GitHub repository and creates a file tree using the `data.tree` package to create a simple, human-readable visualization of the folder hierarchy. Folders can be specified for exclusion in which case the number of elements within them is listed but not the names of those objects. This function only works on repositories (public or private) to which you have access. 
#' 
#' @param repo (character) full URL for a github repository (including "github.com")
#' @param exclude (character) vector of folder names to exclude from the file tree. Names must match the folder name exactly and every folder with that name is excluded. If `NULL` (the default) no folders are excluded
#' @param quiet (logical) whether to print an informative message as the contents of each folder is being listed and as the tree is prepared from that information
#' 
#' @return (node / R6) `data.tree` package object class
#' 
#' @importFrom magrittr %>%
#' @export
#' 
#' @examples
#' \dontrun{
#' # Create a file tree for the `supportR` package GitHub repository
#' supportR::github_tree(repo = "github.com/njlyon0/supportR", exclude = c("man", "docs", ".github"))
#' }
#' 
github_tree <- function(repo = NULL, exclude = NULL, quiet = FALSE){
  # Squelch visible bindings NOTE
  depth <- excl_root <- exclude_num <- NULL
  path <- pathString <- type <- name <- NULL
  
  # Run that on a repository
  repo_conts <- github_ls(repo = repo, folder = NULL, quiet = quiet) %>%
    # Complete the path by adding each file to the end of its path
    dplyr::mutate(path = paste0(path, "/", name)) %>%
    # Calculate the 'depth' (i.e., number of folders) of each path
    dplyr::group_by(path) %>%
    dplyr::mutate(depth = max(stringr::str_count(string = path, pattern = "/"))) %>%
    dplyr::ungroup()
  
  # If any folders are marked for exclusion, handle those
  if(is.null(exclude) != TRUE){

    # Split each path into its parts (i.e., folder names and the item's own name)
    path_parts <- stringr::str_split(string = repo_conts$path, pattern = "/")

    # Make an empty vector for the path to the excluded folder (if any) that each item is in
    excl_root <- rep(x = NA, times = nrow(repo_conts))

    # Identify the excluded folder that each item is in
    for(k in seq_along(path_parts)){

      # Identify the parts of this path
      parts <- path_parts[[k]]

      # Only folders can be excluded (so ignore the name of a file)
      if(repo_conts$type[k] != "dir"){
        folder_parts <- parts[-length(parts)]
      } else {
        folder_parts <- parts
      }

      # Find the first (i.e., shallowest) folder that exactly matches an excluded folder name
      first_excl <- which(folder_parts %in% exclude)[1]

      # If there is one, identify the path to that folder
      if(is.na(first_excl) != TRUE){
        excl_root[k] <- paste(parts[1:first_excl], collapse = "/")
      }
    }

    # Add this information to the contents
    conts_v2 <- dplyr::mutate(repo_conts, excl_root = excl_root)

    # Identify all contents we unambiguously want to retain
    conts_keep <- dplyr::filter(conts_v2, is.na(excl_root))

    # Identify the excluded folders themselves
    conts_drop_dirs <- dplyr::filter(conts_v2, path == excl_root)

    # Count the number of items inside of each excluded folder (not counting the folder itself)
    excl_counts <- conts_v2 %>%
      dplyr::filter(is.na(excl_root) != TRUE & path != excl_root) %>%
      dplyr::count(excl_root, name = "exclude_num")

    # Make a duplicate of the excluded folders where we build in the number of dropped items
    conts_drop_items <- conts_drop_dirs %>%
      dplyr::left_join(y = excl_counts, by = "excl_root") %>%
      dplyr::mutate(exclude_num = ifelse(test = is.na(exclude_num), yes = 0, no = exclude_num)) %>%
      dplyr::mutate(path = paste0(path, "/", paste0(exclude_num, " excluded items")))

    # Recombine them into one dataframe
    conts_v3 <- dplyr::bind_rows(conts_keep, conts_drop_dirs, conts_drop_items) %>%
      # Pare down to only path column
      dplyr::select(path)

    # If no folders are flagged for exclusion, skip that whole set of steps
  } else { conts_v3 <- repo_conts }

  # Message tree processing
  if(quiet != TRUE){ message("Preparing file tree") }
  
  # Identify maximum depth of folders
  max_depth <- base::max(stringr::str_count(string = conts_v3$path, pattern = "/")) + 1
  
  # Make into a dataframe where each path is a row and each column is a folder
  path_df <- tidyr::separate_wider_delim(data = conts_v3, cols = path,
      delim = '/', too_few = "align_start", 
      names = paste0("V", 1:max_depth)) %>%
    # Also retreieve the full path string
    dplyr::mutate(pathString = conts_v3$path) %>%
    # Oder by path
    dplyr::arrange(pathString)
  
  # Strip out folder paths
  repo_tree <- data.tree::as.Node(path_df)
  
  # Return this
  return(repo_tree) }
