#' @title Create an Ordination with Ellipses for Groups
#' 
#' @description Produces a Nonmetric Multidimensional Scaling (NMS) or Principal Coordinate Analysis (PCoA) for up to 10 groups. Draws an ellipse around the standard deviation of the points in each group. By default, assigns a unique color (colorblind-safe) and point shape for each group. If the user supplies colors/shapes then the function can support more than 10 groups. If the user supplies fewer colors/shapes than there are groups, the supplied values are re-used. For NMS ordinations, includes the stress as the legend title (see `?vegan::metaMDS` for explanation of "stress"). For PCoA ordinations includes the percent variation explained parenthetically in the axis labels.
#' 
#' @param mod (pcoa | monoMDS/metaMDS) object returned by `ape::pcoa` or `vegan::metaMDS`
#' @param grps (vector or factor) vector of categorical groups for data. Must be same length as number of rows in original data object
#' @param ... additional arguments passed to `graphics::plot`, `graphics::points`, `scales::alpha`, `vegan::ordiellipse`, or `graphics::legend`. Open a GitHub Issue if function must support additional arguments
#' 
#' @return (plot) base R ordination with an ellipse for each group
#' 
#' @export
#' 
#' @examples
#' \donttest{
#' # Use data from the vegan package
#' utils::data("varespec", package = 'vegan')
#' 
#' # Make some columns of known number of groups
#' treatment <- c(rep.int("Trt1", (nrow(varespec)/4)),
#'  rep.int("Trt2", (nrow(varespec)/4)),
#'  rep.int("Trt3", (nrow(varespec)/4)),
#'  rep.int("Trt4", (nrow(varespec)/4)))
#' 
#' # And combine them into a single data object
#' data <- cbind(treatment, varespec)
#' 
#' # Get a distance matrix from the data
#' dist <- vegan::vegdist(varespec, method = 'kulczynski')
#' 
#' # Perform PCoA / NMS
#' pcoa_mod <- ape::pcoa(dist)
#' nms_mod <- vegan::metaMDS(data[-1], autotransform = FALSE, expand = FALSE, k = 2, try = 50)
#' 
#' # Create PCoA ordination (with optional agruments)
#' supportR::ordination(mod = pcoa_mod, grps = data$treatment, 
#'  bg = c("red", "blue", "purple", "orange"),
#'  lty = 2, col = "black")
#' 
#' # Create NMS ordination
#' supportR::ordination(mod = nms_mod, grps = data$treatment, alpha = 0.3, 
#'  x = "topright", legend = LETTERS[1:4])
#' }
#' 
ordination <- function(mod = NULL, grps = NULL, ...){

  # Error checks for provided model
  if(is.null(mod) || all(class(mod) %in% c("pcoa", "metaMDS", "monoMDS")) != TRUE)
    stop("'mod' must be provided as an object returned by 'ape::pcoa' or 'vegan::metaMDS'")

  # Error check for groups
  if(is.null(grps) || (is.vector(grps) != TRUE & is.factor(grps) != TRUE))
    stop("'grps' must be provided as a vector or factor")

  # Identify group names (factor level order for factors, order of appearance otherwise)
  if(is.factor(grps) == TRUE){
    grp_names <- levels(droplevels(grps))
  } else {
    grp_names <- as.character(unique(grps))
  }

  # Make a character version of the groups (for matching each row to its group's aesthetics)
  grp_chr <- as.character(grps)

  # Model-specific stuff
  ## Principal Coordinates Analysis
  if(all(class(mod) == "pcoa")){

    # Define actual model object (with plot-able data points)
    mod_actual <- mod$vectors
    mod_points <- mod_actual

    # Create informative plot labels
    xlab_actual <- paste0("PC1 (", round(mod$values$Relative_eig[1] * 100, digits = 2), "%)")
    ylab_actual <- paste0("PC2 (", round(mod$values$Relative_eig[2] * 100, digits = 2), "%)")
    leg_title <- NULL
  }

  ## Non-Metric Multidimensional Scaling
  if(all(class(mod) %in% c("metaMDS", "monoMDS"))){

    # Define actual model object (with plot-able data points)
    mod_actual <- mod
    mod_points <- mod_actual$points

    # Create informative axis labels
    xlab_actual <- "NMS Axis 1"
    ylab_actual <- "NMS Axis 2"
    leg_title <- paste0("Stress = ", round(mod_actual$stress, digits = 3))
  }

  # Error out for mismatch in ordination data and group vector
  if(nrow(mod_points) != length(grps))
    stop("Incorrect number of groups provided relative to model.",
      "\n  ", length(grps), " groups specified but model has ",
      nrow(mod_points), " rows")

  # Identify arguments in `...` argument
  bonus_args <- list(...)

  # Add in defaults for each supported argument if they are absent
  if("cex.lab" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("cex.lab" = 1.25))
  }
  if("cex.axis" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("cex.axis" = 1))
  }
  if("cex" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("cex" = 1.5))
  }
  if("alpha" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("alpha" = 0.99))
  }
  if("lty" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("lty" = 1))
  }
  if("x" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("x" = "bottomleft"))
  }
  if("legend" %in% names(bonus_args) != TRUE){
    bonus_args <- append(x = bonus_args, values = list("legend" = grp_names))
  }

  # Certain aesthetics (point / line color and point shape) need to be handled separately
  aes_list <- ordination_aes(grp_names = grp_names, bonus_args = bonus_args)

  # Extract each part of that list
  colors_line_actual <- aes_list$line_cols
  colors_pt_actual <- aes_list$pt_cols
  shapes_actual <- aes_list$shapes
  bonus_args <- aes_list$bonus_args

  # Separate them based on which sub-function they belong with
  graphics.plot_args <- bonus_args[which(names(bonus_args) %in% c("cex.lab", "cex.axis"))]
  graphics.points_args <- bonus_args[which(names(bonus_args) %in% c("cex"))]
  scales.alpha_args <- bonus_args[which(names(bonus_args) %in% c("alpha"))]
  vegan.ordiellipse_args <- bonus_args[which(names(bonus_args) %in% c("lty"))]
  graphics.legend_args <- bonus_args[which(names(bonus_args) %in% c("x", "legend"))]

  # Identify any named bonus arguments that aren't identified above
  missing_args <- setdiff(x = names(bonus_args),
    y = c("cex.lab", "cex.axis", "cex", "alpha", "lty", "x", "legend"))

  # Warning if any are found
  if(length(missing_args) != 0){
    warning("Unknown additional arguments detected: '",
      paste(missing_args, collapse = "', '"), "'",
      "\nThose arguments are ignored.",
      "\nPlease open a GitHub issue to expand function behavior.") }

  # Create blank plot
  do.call(what = graphics::plot,
    args = append(x = graphics.plot_args,
      values = list("x" = mod_points, "type" = "n", "col" = "white", "pch" = 1, "xlab" = xlab_actual, "ylab" = ylab_actual)))

  # Identify the fill color of each point (with desired transparency)
  point_colors <- do.call(what = scales::alpha,
    args = append(x = scales.alpha_args, values = list("colour" = unname(colors_pt_actual[grp_chr]))))

  # Add all points (each with the color and shape of its own group)
  do.call(what = graphics::points,
    args = append(x = graphics.points_args,
      values = list("x" = mod_points[, 1],
        "y" = mod_points[, 2],
        "pch" = unname(shapes_actual[grp_chr]),
        "bg" = point_colors)))

  # With all of the points plotted, add ellipses of matched colors
  ## `vegan::ordiellipse` assigns colors by position in this group order (not by name)
  ellipse_order <- names(table(grps))
  do.call(what = vegan::ordiellipse,
    args = append(x = vegan.ordiellipse_args,
      values = list("ord" = mod_actual,
        "groups" = grps,
        "col" = unname(colors_line_actual[ellipse_order]),
        "display" = "sites",
        "kind" = "sd",
        "lwd" = 2, "label" = FALSE)))

  # Finally, add a legend
  do.call(what = graphics::legend,
    args = append(x = graphics.legend_args,
      values = list("bty" = "n",
        "title" = leg_title,
        "pt.cex" = 1.25, "cex" = 1.15,
        "pch" = shapes_actual,
        "pt.bg" = colors_pt_actual)))

  }

#' @title Identify Point / Line Colors and Point Shapes for Each Ordination Group
#'
#' @description Identifies the point fill color, line color, and point shape of each group in an ordination. Uses user-supplied values (from `bg`, `col`, and `pch`) if they are provided and default values otherwise. User-supplied values are re-used if there are fewer values than groups. Default values support up to 10 groups.
#'
#' @param grp_names (character) vector of unique group names
#' @param bonus_args (list) named list of additional arguments passed to `ordination`
#'
#' @return (list) four-element list including (1) line colors, (2) point colors, and (3) point shapes (each named by group) and (4) the additional arguments without `bg`, `col`, or `pch`
#'
ordination_aes <- function(grp_names = NULL, bonus_args = NULL){

  # Count the groups
  grp_count <- length(grp_names)

  # Error out if default aesthetics are needed but there are too many groups for them
  if(grp_count > 10 & ("bg" %in% names(bonus_args) != TRUE | "pch" %in% names(bonus_args) != TRUE)){
    stop("Default colors/shapes only support up to 10 groups but ", grp_count, " groups were found.",
      "\n  Please supply colors to 'bg' (and optionally 'col') and shapes to 'pch'")
  }

  # Define default colors
  default_cols <- c('#41b6c4', '#c51b7d', '#7fbc41', '#d73027', '#4575b4',
    '#e08214', '#8073ac', '#f1b6da', '#b8e186', '#8c96c6')

  # Define default shapes
  default_shps <- rep(x = 21:25, times = 2)

  ## Point color
  if("bg" %in% names(bonus_args) == TRUE){

    # Re-use user-supplied colors as needed to get one per group
    needed_pt_cols <- rep_len(x = bonus_args$bg, length.out = grp_count)
  } else {

    # Crop default colors to desired length
    needed_pt_cols <- default_cols[1:grp_count]
  }

  ## Line color
  if("col" %in% names(bonus_args) == TRUE){

    # Re-use user-supplied colors as needed to get one per group
    needed_line_cols <- rep_len(x = bonus_args$col, length.out = grp_count)
  } else {

    # Use the point colors
    needed_line_cols <- needed_pt_cols
  }

  ## Point shapes
  if("pch" %in% names(bonus_args) == TRUE){

    # Re-use user-supplied shapes as needed to get one per group
    needed_shps <- rep_len(x = bonus_args$pch, length.out = grp_count)
  } else {

    # Crop default shapes to desired length
    needed_shps <- default_shps[1:grp_count]
  }

  # Make each a named vector
  colors_pt_actual <- supportR::name_vec(content = needed_pt_cols, name = grp_names)
  colors_line_actual <- supportR::name_vec(content = needed_line_cols, name = grp_names)
  shapes_actual <- supportR::name_vec(content = needed_shps, name = grp_names)

  # Remove the user-supplied values from the argument list
  bonus_args <- bonus_args[names(bonus_args) %in% c("bg", "col", "pch") != TRUE]

  # Assemble output list
  aes_list <- list("line_cols" = colors_line_actual,
    "pt_cols" = colors_pt_actual,
    "shapes" = shapes_actual,
    "bonus_args" = bonus_args)

  # Return that
  return(aes_list) }
