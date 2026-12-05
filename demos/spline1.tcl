package require Tk
package require rbc::graphtoolbar
namespace import ::rbc::*

### The script can be run from any location. It loads the files it needs from the demo directory.
set DemoDir [file normalize [file dirname [info script]]]

### Load common commands and create non-rbc GUI elements.
source $DemoDir/scripts/common.tcl
option add *graph.Element.ScaleSymbols true

### Make and fill small vectors
vector create x y
x seq 10 0 -0.5
y expr sin(x^3)
x expr x*x
x sort y
vector create x2 y1 y2 y3

### make and fill (x only) large vectors
x populate x2 10

### natural spline interpolation
spline natural x y x2 y1

### quadratic spline interpolation
spline quadratic x y x2 y2

### make plot
set graph [graphtoolbar .g -width 800 -height 500 -type graph -controlmode context -zoom -zoomtitle -zoommark\
                   -crosshairs -crosshairsmode current -scaletoggle y -activelegend -zoomwheel -pan -autoscale]

$graph graph xaxis configure -title "x\u00b2"
$graph graph yaxis configure -title "sin(y\u00b3)"
$graph graph pen configure activeLine -pixels 5
$graph graph element create Original -x x -y y -color red4 -fill red -pixels 5 -symbol circle
$graph graph element create Natural -x x2 -y y1 -color green4 -fill green -pixels 3 -symbol triangle
$graph graph element create Quadratic -x x2 -y y2 -color blue4 -fill orange2 -pixels 3 -symbol arrow
pack $graph -fill both -expand 1
$graph graph grid on
