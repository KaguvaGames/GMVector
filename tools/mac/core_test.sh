#!/bin/bash
# From the laptop: sends the C++ sources to the Mac and tests it there
cd "$(dirname "$0")/../.."; S="source/GMVector_gml/extensions/GMVector/source/src source/GMVector_gml/extensions/GMVector/source/third_party"
tar cf - tests source/GMVector_gml/datafiles $S | ssh macmini 'mkdir -p ~/Github/GMVector && cd ~/Github/GMVector && rm -rf source/GMVector_gml/datafiles '$S' && tar xf -' && ssh macmini "SAN=$SAN bash ~/tools/heavy.sh bash ~/Github/GMVector/tests/run.sh $*"
