import React, { useState, useEffect, useRef, useMemo } from "react";
import {
  AppRegistry,
  View,
  Text,
  Image,
  TextInput,
  Pressable,
  NativeModules,
  FlatList,
  ScrollView,
  Modal,
  Switch,
  StyleSheet,
  StatusBar,
  Alert,
  AppState,
  BackHandler,
  Platform,
  requireNativeComponent,
  useWindowDimensions,
  ActivityIndicator,
} from "react-native";
import icons from "./glyph.json";
const G = NativeModules.Gallery,
  Petal = requireNativeComponent("GapixPetal");
const purple = "#c6afff",
  rose = "#ffa4ca",
  ink = "#f6ecff",
  bg = "#140a24",
  card = "#29193f",
  dim = "#cbbfda";
const I = ({ name, color = ink, size = 24 }) => (
  <Text
    allowFontScaling={false}
    style={{ fontFamily: "MaterialCommunityIcons", fontSize: size, color }}
  >
    {String.fromCodePoint(icons[name] || icons.circle)}
  </Text>
);
const T = ({ children, style, ...rest }) => (
  <Text style={[{ color: ink, fontSize: 15 }, style]} {...rest}>
    {children}
  </Text>
);
function Button({
  name,
  label,
  action,
  accent = false,
  style,
  disabled = false,
}) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label || name}
      disabled={disabled}
      onPress={action}
      style={({ pressed }) => [
        s.btn,
        accent && { backgroundColor: rose },
        style,
        { opacity: disabled ? 0.45 : pressed ? 0.6 : 1 },
      ]}
    >
      {name && <I name={name} color={accent ? bg : ink} size={22} />}
      {label && (
        <T style={{ color: accent ? bg : ink, fontWeight: "600" }}>{label}</T>
      )}
    </Pressable>
  );
}
const day = new Intl.DateTimeFormat("id-ID", {
  day: "numeric",
  month: "short",
  year: "numeric",
  weekday: "short",
});
const month = new Intl.DateTimeFormat("id-ID", {
  month: "long",
  year: "numeric",
});
const nameOf = (f) => f.split("/").filter(Boolean).pop();
const duration = (n) =>
  Math.floor(n / 60) + ":" + String(n % 60).padStart(2, "0");
function App() {
  const { width, height } = useWindowDimensions(),
    [all, data] = useState([]),
    [allowed, allow] = useState(false),
    [full, setFull] = useState(false),
    [busy, spin] = useState(true),
    [screen, tab] = useState("Galeri"),
    [album, folder] = useState(""),
    [q, search] = useState(""),
    [find, showFind] = useState(false),
    [picked, pick] = useState(new Set()),
    [panel, show] = useState(false),
    [session, setSession] = useState({}),
    [edit, setEdit] = useState(false),
    [preview, open] = useState(-1),
    [track, trackHeight] = useState(0),
    [y, scroll] = useState(0),
    [drag, dragging] = useState(false),
    [start, starting] = useState(false);
  const list = useRef(),
    version = useRef(0),
    origin = useRef(0);
  const online = session.url?.startsWith("http"),
    albums = screen === "Album" && !album;
  const clear = () => pick(new Set());
  async function load() {
    const seq = ++version.current;
    try {
      let d = JSON.parse(await G.read());
      if (seq !== version.current) return;
      data(d.rows);
      allow(d.allowed);
      setFull(d.full);
      clear();
    } catch (e) {
      if (seq === version.current) Alert.alert("Galeri", e.message);
    } finally {
      spin(false);
    }
  }
  useEffect(() => {
    load();
    const sub = AppState.addEventListener("change", (v) => {
      if (v === "active") load();
    });
    return () => sub.remove();
  }, []);
  useEffect(() => {
    let live = true;
    const tick = async () => {
      try {
        let r = JSON.parse(await G.session());
        if (live) {
          setSession((old) =>
            old.url === r.url && old.pin === r.pin ? old : r,
          );
          if (r.url) starting(false);
        }
      } catch {
        starting(false);
      }
    };
    tick();
    let t = setInterval(tick, panel ? 600 : 3500);
    return () => {
      live = false;
      clearInterval(t);
    };
  }, [panel]);
  function reset() {
    clear();
    open(-1);
    list.current?.scrollToOffset({ offset: 0, animated: false });
    scroll(0);
  }
  function navigate(t, f = "") {
    reset();
    tab(t);
    folder(f);
    search("");
    showFind(false);
  }
  useEffect(() => {
    const sub = BackHandler.addEventListener("hardwareBackPress", () => {
      if (picked.size) clear();
      else if (find) {
        showFind(false);
        search("");
      } else if (album) navigate("Album");
      else if (screen !== "Galeri") navigate("Galeri");
      else return false;
      return true;
    });
    return () => sub.remove();
  });
  const cols = albums ? 2 : Math.max(3, Math.floor(width / 86)),
    side = Math.floor((width - 8) / cols);
  const { rows, items, total } = useMemo(() => {
    const items = [],
      rows = [],
      map = new Map();
    let prev = "",
      group,
      line,
      offset = 0;
    for (let a of all) {
      if (
        (album && a[4] !== album) ||
        (screen === "Video" && !a[2].startsWith("video/")) ||
        !(a[1] + " " + a[4]).toLowerCase().includes(q.trim().toLowerCase())
      )
        continue;
      if (albums) {
        if (map.has(a[4])) {
          map.get(a[4]).count++;
          continue;
        }
        a = [...a];
        a.count = 1;
        map.set(a[4], a);
      }
      const d = albums ? "" : day.format(a[3]);
      if (d !== prev) {
        prev = d;
        line = null;
        group = { d, ids: [], pos: offset, h: 58, date: a[3] };
        rows.push(group);
        offset += 58;
      }
      if (!line || line.cells.length === cols) {
        line = {
          cells: [],
          h: side + (albums ? 47 : 0),
          pos: offset,
          date: a[3],
        };
        rows.push(line);
        offset += line.h;
      }
      if (group) group.ids.push(a[0]);
      line.cells.push(items.length);
      items.push(a);
    }
    return { rows, items, total: offset };
  }, [all, album, q, screen, cols, side]);
  const toggle = (ids) => {
    let a = new Set(picked),
      del = ids.every((id) => a.has(id));
    for (let id of ids)
      if (del) a.delete(id);
      else a.add(id);
    pick(a);
  };
  function act(op, ids) {
    G.action(op, ids)
      .then(() => {
        if (op !== "video") clear();
      })
      .catch((e) => Alert.alert("Gapix", e.message));
  }
  function view(i) {
    let a = items[i];
    if (!a) return;
    if (a[2].startsWith("video/")) act("video", [a[0]]);
    else open(i);
  }
  const range = Math.max(0, total + 98 - track),
    top = range ? Math.min(1, y / range) * (track - 54) : 0;
  const seek = (e) => {
    let offset =
      Math.max(
        0,
        Math.min(
          1,
          (e.nativeEvent.pageY - origin.current - 27) / Math.max(1, track - 54),
        ),
      ) * range;
    scroll(offset);
    list.current?.scrollToOffset({ animated: false, offset });
  };
  const render = ({ item: r }) =>
    r.d ? (
      <Pressable
        onPress={() => toggle(r.ids)}
        style={[s.row, { height: 58, paddingHorizontal: 11 }]}
      >
        <T style={s.day}>{r.d}</T>
        <I
          name={
            r.ids.every((id) => picked.has(id))
              ? "check-circle"
              : "check-circle-outline"
          }
          color={purple}
        />
      </Pressable>
    ) : (
      <View style={{ flexDirection: "row", height: r.h }}>
        {r.cells.map((i) => {
          const a = items[i];
          return (
            <Pressable
              key={a[0]}
              accessibilityLabel={a[1]}
              onLongPress={() => !albums && toggle([a[0]])}
              onPress={() =>
                albums
                  ? navigate("Album", a[4])
                  : picked.size
                    ? toggle([a[0]])
                    : view(i)
              }
              style={{ width: side, padding: 1.5 }}
            >
              <View
                style={{
                  height: side - 3,
                  overflow: "hidden",
                  borderRadius: albums ? 24 : 5,
                }}
              >
                <Petal
                  pointerEvents="none"
                  style={{ flex: 1 }}
                  sourceUri={a[5]}
                  marked={picked.has(a[0])}
                />
                {!albums && a[2].startsWith("video/") && (
                  <T style={s.duration}>▶ {duration(a[6])}</T>
                )}
              </View>
              {albums && (
                <T numberOfLines={1} style={{ margin: 8 }}>
                  {nameOf(a[4])} · {a.count}
                </T>
              )}
            </Pressable>
          );
        })}
      </View>
    );
  const photo = items[preview];
  return (
    <View style={s.root}>
      <StatusBar backgroundColor={bg} barStyle="light-content" />
      <View style={[s.row, { padding: 12, gap: 6 }]}>
        {picked.size ? (
          <>
            <Button name="close" action={clear} />
            <T style={{ flex: 1, fontSize: 19 }}>{picked.size} dipilih</T>
            <Button
              name="check-all"
              label={picked.size === items.length ? "Batalkan" : "Pilih semua"}
              action={() => toggle(items.map((a) => a[0]))}
            />
          </>
        ) : find ? (
          <>
            <Button
              name="arrow-left"
              action={() => {
                search("");
                showFind(false);
                reset();
              }}
            />
            <TextInput
              autoFocus
              value={q}
              placeholder="Cari foto atau album"
              placeholderTextColor={dim}
              onChangeText={(t) => {
                search(t);
                reset();
              }}
              style={{ flex: 1, color: ink, fontSize: 17 }}
            />
          </>
        ) : (
          <>
            {album && (
              <Button name="arrow-left" action={() => navigate("Album")} />
            )}
            <T numberOfLines={1} style={s.title}>
              {album ? nameOf(album) : "Gapix"}
            </T>
            <Button name="magnify" action={() => showFind(true)} />
            <Button
              accent
              name="wifi"
              label={online ? "Aktif" : "Bagikan"}
              action={() => show(true)}
              disabled={!allowed}
            />
          </>
        )}
      </View>
      {!full && !busy && (
        <Button
          style={{ marginHorizontal: 12 }}
          label={
            allowed ? "Akses terbatas · Atur izin" : "Izinkan foto dan video"
          }
          name="image-multiple-outline"
          action={() => G.permission()}
        />
      )}
      <View
        style={{ flex: 1 }}
        onLayout={(e) => trackHeight(e.nativeEvent.layout.height)}
      >
        {busy ? (
          <ActivityIndicator color={purple} />
        ) : (
          <FlatList
            ref={list}
            data={rows}
            extraData={picked}
            renderItem={render}
            keyExtractor={(_, i) => String(i)}
            getItemLayout={(_, i) => ({
              index: i,
              offset: rows[i]?.pos || 0,
              length: rows[i]?.h || 0,
            })}
            windowSize={6}
            initialNumToRender={10}
            contentContainerStyle={{ paddingHorizontal: 4, paddingBottom: 98 }}
            onScroll={(e) => {
              if (!drag) scroll(Math.max(0, e.nativeEvent.contentOffset.y));
            }}
            scrollEventThrottle={60}
            showsVerticalScrollIndicator={false}
            onRefresh={load}
            refreshing={false}
            ListEmptyComponent={
              <T style={{ textAlign: "center", margin: 36, color: dim }}>
                {q
                  ? "Tidak ada hasil."
                  : allowed
                    ? "Belum ada media."
                    : "Pilih akses penuh untuk melihat semua album."}
              </T>
            }
          />
        )}
        {range > 0 && track > 54 && (
          <View
            style={{
              position: "absolute",
              right: 0,
              top,
              height: 54,
              width: 32,
              alignItems: "flex-end",
            }}
            onStartShouldSetResponder={() => true}
            onResponderGrant={(e) => {
              origin.current = e.nativeEvent.pageY - top - 27;
              dragging(true);
            }}
            onResponderMove={seek}
            onResponderRelease={() => dragging(false)}
            onResponderTerminate={() => dragging(false)}
          >
            <View
              pointerEvents="none"
              style={{
                height: 54,
                width: drag ? 25 : 12,
                borderRadius: 22,
                backgroundColor: drag ? rose : purple,
              }}
            />
            {drag && rows.length > 0 && (
              <T style={s.bubble}>
                {month.format(
                  (rows.find((r) => r.pos + r.h > y) || rows[rows.length - 1])
                    .date,
                )}
              </T>
            )}
          </View>
        )}
      </View>
      <View style={s.dock}>
        {picked.size ? (
          <>
            <Button
              accent
              name="share-variant-outline"
              label="Bagikan"
              action={() => act("send", [...picked])}
            />
            {Platform.Version >= 30 && (
              <Button
                name="trash-can-outline"
                label="Sampah"
                action={() => act("trash", [...picked])}
              />
            )}
          </>
        ) : (
          ["Galeri", "Video", "Album"].map((m, i) => (
            <Button
              key={m}
              style={{ backgroundColor: screen === m ? purple : "transparent" }}
              accent={screen === m}
              name={
                ["image-multiple-outline", "movie-outline", "folder-outline"][i]
              }
              label={screen === m ? m : null}
              action={() => navigate(m)}
            />
          ))
        )}
      </View>
      <Modal
        visible={panel}
        transparent
        animationType="slide"
        onRequestClose={() => show(false)}
      >
        <View style={s.veil}>
          <Pressable style={{ flex: 1 }} onPress={() => show(false)} />
          <ScrollView
            style={s.sheet}
            contentContainerStyle={{ padding: 24, gap: 16 }}
          >
            <View style={s.row}>
              <T style={{ fontSize: 24, fontWeight: "600" }}>
                {online ? "Gapix di browser" : "Bagikan via Wi-Fi"}
              </T>
              <Button name="close" action={() => show(false)} />
            </View>
            {online ? (
              <>
                <T selectable style={{ fontSize: 23, color: purple }}>
                  {session.url}
                </T>
                {session.direct !== session.url && (
                  <T selectable>Alternatif {session.direct}</T>
                )}
                <Image
                  source={{ uri: session.qr }}
                  style={{
                    height: 160,
                    width: 160,
                    borderRadius: 16,
                    alignSelf: "center",
                  }}
                />
                <T
                  style={{
                    textAlign: "center",
                    fontSize: 31,
                    letterSpacing: 5,
                  }}
                >
                  PIN {session.pin}
                </T>
                <T style={{ color: dim }}>
                  {session.write
                    ? "Mode kelola. Buka Gapix untuk menyetujui perubahan."
                    : "Hanya lihat dan unduh."}{" "}
                  Sesi berakhir setelah 2 jam.
                </T>
                <Button
                  accent
                  label="Hentikan sesi"
                  action={() => {
                    G.server(false, false);
                    setEdit(false);
                    starting(false);
                  }}
                />
              </>
            ) : (
              <>
                <T style={s.body}>
                  Semua foto dan video yang diizinkan akan terlihat oleh siapa
                  pun yang memasukkan PIN, termasuk tangkapan layar.
                </T>
                <View style={s.row}>
                  <T>Izinkan kelola file</T>
                  <Switch
                    value={edit}
                    onValueChange={setEdit}
                    trackColor={{ true: purple }}
                  />
                </View>
                <T style={s.body}>
                  Gunakan Wi-Fi pribadi. Foto dan PIN dikirim lewat HTTP tanpa
                  enkripsi.
                </T>
                {!!session.url && <T style={{ color: rose }}>{session.url}</T>}
                <Button
                  accent
                  name="wifi"
                  disabled={start}
                  label={start ? "Memulai…" : "Mulai berbagi"}
                  action={() => {
                    starting(true);
                    G.server(true, edit);
                    setTimeout(() => starting(false), 6500);
                  }}
                />
              </>
            )}
          </ScrollView>
        </View>
      </Modal>
      <Modal
        visible={!!photo}
        animationType="fade"
        onRequestClose={() => open(-1)}
      >
        {photo && (
          <View style={s.root}>
            <View style={[s.row, { padding: 12 }]}>
              <Button name="arrow-left" action={() => open(-1)} />
              <T style={{ flex: 1, padding: 12 }} numberOfLines={1}>
                {photo[1]}
              </T>
              <Button
                name="share-variant-outline"
                action={() => act("send", [photo[0]])}
              />
            </View>
            <Image
              source={{ uri: photo[5] }}
              resizeMethod="resize"
              resizeMode="contain"
              style={{ flex: 1 }}
            />
            <View style={[s.row, { padding: 15 }]}>
              <Button
                name="chevron-left"
                disabled={!preview}
                action={() => view(preview - 1)}
              />
              <T>
                {preview + 1} / {items.length}
              </T>
              <Button
                name="chevron-right"
                disabled={preview === items.length - 1}
                action={() => view(preview + 1)}
              />
            </View>
          </View>
        )}
      </Modal>
    </View>
  );
}
const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: bg },
  title: {
    color: ink,
    fontSize: 27,
    fontWeight: "600",
    letterSpacing: -1,
    flex: 1,
    paddingLeft: 6,
  },
  row: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
  },
  btn: {
    paddingHorizontal: 14,
    height: 48,
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: 8,
    borderRadius: 30,
    backgroundColor: card,
  },
  day: { fontFamily: "serif", fontSize: 20, color: ink },
  duration: {
    position: "absolute",
    right: 3,
    top: 3,
    fontSize: 11,
    padding: 3,
    backgroundColor: "#0009",
    borderRadius: 6,
  },
  bubble: {
    right: 36,
    position: "absolute",
    width: 170,
    padding: 14,
    borderRadius: 28,
    textAlign: "center",
    backgroundColor: rose,
    color: bg,
  },
  dock: {
    position: "absolute",
    alignSelf: "center",
    bottom: 15,
    backgroundColor: card,
    borderRadius: 40,
    flexDirection: "row",
    padding: 7,
    gap: 6,
    elevation: 8,
  },
  sheet: {
    maxHeight: "94%",
    flexGrow: 0,
    borderTopLeftRadius: 36,
    borderTopRightRadius: 36,
    backgroundColor: "#231434",
  },
  veil: { flex: 1, backgroundColor: "#0008", justifyContent: "flex-end" },
  body: { lineHeight: 23, color: dim },
});
AppRegistry.registerComponent("Gapix", () => App);
