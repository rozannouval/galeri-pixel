const { test } = require("node:test");
const assert = require("node:assert/strict");
const React = require("react"),
  { act, create } = require("react-test-renderer");
const { transformSync } = require("esbuild"),
  { readFileSync } = require("node:fs");
const code = transformSync(readFileSync("index.js", "utf8"), {
  loader: "jsx",
  format: "cjs",
}).code;
test("Select, select all, clear, date selection, album and sharing sheet", async () => {
  let App, root;
  const rows = Array.from({ length: 9 }, (_, i) => [
    "id" + i,
    "foto" + i,
    "image/jpeg",
    1720000000000 - i * 86400000,
    "Pictures/A/",
    "content://media/" + i,
    0,
  ]);
  const events = { addEventListener: () => ({ remove() {} }) };
  const fake = {
    View: "View",
    Text: "Text",
    Image: "Image",
    TextInput: "Input",
    Pressable: "Button",
    StatusBar: "StatusBar",
    Switch: "Switch",
    ScrollView: "ScrollView",
    ActivityIndicator: "Busy",
    BackHandler: events,
    AppState: events,
    StyleSheet: { create: (x) => x },
    Platform: { Version: 35 },
    requireNativeComponent: () => "Petal",
    useWindowDimensions: () => ({ width: 400, height: 900 }),
    AppRegistry: {
      registerComponent(n, app) {
        assert.equal(n, "Gapix");
        App = app();
      },
    },
    Modal: ({ visible, children }) => (visible ? children : null),
    FlatList: React.forwardRef(({ data, renderItem }, r) =>
      data.map((item, i) =>
        React.createElement(React.Fragment, { key: i }, renderItem({ item })),
      ),
    ),
    NativeModules: {
      Gallery: {
        session: async () => JSON.stringify({ url: "" }),
        read: async () => JSON.stringify({ allowed: true, full: true, rows }),
      },
    },
  };
  Function(
    "require",
    code,
  )((key) => (key === "react-native" ? fake : require(key)));
  await act(async () => {
    root = create(React.createElement(App));
  });
  const buttons = () => root.root.findAllByType("Button");
  const touch = (key, action = "onPress") =>
    act(() => {
      const b = buttons().find((b) => b.props.accessibilityLabel === key);
      assert.ok(b, key);
      b.props[action]();
    });
  const count = () =>
    root.root.findAllByType("Petal").filter((b) => b.props.marked).length;
  try {
    touch("foto1", "onLongPress");
    assert.equal(count(), 1);
    touch("Pilih semua");
    assert.equal(count(), 9);
    touch("Batalkan");
    assert.equal(count(), 0);
    for (let i = 0; i < 2; i++)
      act(() =>
        buttons()
          .find((b) => !b.props.accessibilityLabel)
          .props.onPress(),
      );
    assert.equal(count(), 0);
    touch("folder-outline");
    assert.equal(root.root.findAllByType("Petal").length, 1);
    touch("Bagikan");
    assert.ok(
      buttons().some((b) => b.props.accessibilityLabel === "Mulai berbagi"),
    );
  } finally {
    act(() => root.unmount());
  }
});
