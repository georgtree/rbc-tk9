# ------------------------------------------------------------------------------
#  RBC Demo barchart1.tcl
#
#  A conventional barchart with stipple patterns and error bars.
# ------------------------------------------------------------------------------

package require Tk
package require rbc::graphtoolbar
namespace import rbc::*


### The script can be run from any location. It loads the files it needs from the demo directory.
set DemoDir [file normalize [file dirname [info script]]]

source $DemoDir/scripts/common.tcl
set HeaderText [MakeLine {
    |This is an example of the barchart graph with stipple pattern as a bar's filling.
}]
CommonHeader .header $HeaderText 6 $DemoDir
ExpandableText .details 800 {Availible actions} {
- Zoom box selection: left mouse button press + motion + button release;
- Reverse zoom/pan to the previous state:  middle mouse button click;
- Zoom with mouse wheel: press and hold Ctrl + wheel scroll;
- Selected axis zoom: put mouse pointer over axis + press and hold Ctrl + wheel scroll;
- Panning: press and hold Shift + left mouse button press and hold + motion;
- Toggle axive axis scale: left mouse button click over the selected axis;
- Highlight/hide certain plot: left mouse button click of legend, toggle between normal-active-hide state;
- Change crosshairs mode: right mouse button click, and select from four availible modes;}

### Set option defaults for the barchart.
option add *Barchart.title {A Simple Barchart}
option add *Barchart.font {Helvetica 12 bold}
option add *Axis.tickFont {TkFixedFont 10}
option add *Axis.titleFont {Helvetica 12 bold}
option add *x.Rotate 90
option add *x.Command FormatLabel
option add *x.Title {Stipple type}
option add *y.Title {Y Axis Label}
option add *Element.Background white
option add *Element.Relief solid
option add *Element.BorderWidth 1
option add *Grid.dashes {2 4}
option add *Grid.hide no
option add *Grid.mapX {}
option add *Legend.hide no
option add *Legend.Font {TkFixedFont 10}

proc FormatLabel {w value} {
    # Determine the element name from value (an integer index).
    set names [$w element show]
    set index [expr round($value)]
    if {$index!=$value} {
        return $value 
    }
    global elemLabels
    if {[info exists elemLabels($index)]} {
        # In the present example, this text label is returned.
        return $elemLabels($index)
    }
    return $value
}

### Create the barchart.
set barchart [graphtoolbar .bc -width 800 -height 500 -type barchart -zoom -zoomtitle -zoommark -crosshairs\
                      -crosshairsmode closest -scaletoggle y -activelegend -zoomwheel -autoscale]

### Add a bar to .bc for each bitmap in the list.
proc random {{max 1.0} {min 0.0}} {
    global randomSeed
    set randomSeed [expr {(7141*$randomSeed+54773)%259200}]
    set num [expr {$randomSeed/259200.0*($max-$min)+$min}]
    return $num
}
set randomSeed 148230
set bitmaps {bdiagonal1 bdiagonal2 checker2 checker3 cross1 cross2 cross3 crossdiag dot1 dot2 dot3 dot4 fdiagonal1\
                      fdiagonal2 hline1 hline2 lbottom ltop rbottom rtop vline1 vline2}
set count 1
foreach stipple $bitmaps {
    set label [file tail $stipple]
    set label [file root $label] 
    set y [random -2 10]
    set yhigh [expr {$y+0.5}]
    set ylow [expr {$y-0.5}]
    $barchart graph element create $label -y $y -x $count -fg brown -bg #4062BB -stipple\
            @$DemoDir/stipples/${stipple}.xbm -yhigh $yhigh -ylow $ylow
    set elemLabels($count) $label
    incr count
}

### Map everything
grid .header -columnspan 2 -sticky ew
grid .details -sticky ew -padx 15
grid $barchart -sticky nsew
grid columnconfigure . 0 -weight 1
grid rowconfigure . 0 -weight 0
grid rowconfigure . 1 -weight 0
grid rowconfigure . 2 -weight 1
