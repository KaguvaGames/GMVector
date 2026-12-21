// What art.cpp and drawing.cpp share, with some of ThorVG's own headers: what its public ones can't do
#pragma once

#include "tvgPaint.h"
#include "tvgPicture.h"
#include "tvgText.h"

#include <functional>

namespace gmvector
{

tvg::Accessor* accessor();
// f for a paint and everything in it
void walk(tvg::Paint* from, const std::function<void(tvg::Paint*)>& f);
// The shape that a paint draws by itself: a text has one inside. Else nullptr
tvg::Shape* shapeOf(tvg::Paint* p);

} // namespace gmvector
