pragma Singleton
import QtQuick

// The running Service, for this plugin's own bar widget. The shell gives widgets
// inside a replacement bar a facade without services, so serviceFor() returns
// null there and the mini player would stay empty.
QtObject {
  property var service: null
}
