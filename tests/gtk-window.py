# A window with a suggested button over an empty field, for tests/colors-session.sh. Usage: gtk-window.py 3 | 4
import sys, gi
if sys.argv[1] == "4":
    gi.require_version("Adw", "1"); from gi.repository import Adw, Gtk
    def show(app):
        box = Gtk.Box(orientation=1, homogeneous=True); box.append(Gtk.Button(label="Go", css_classes=["suggested-action"])); box.append(Gtk.Box())
        Adw.ApplicationWindow(application=app, content=box).present()
    app = Adw.Application(application_id="monolit.test"); app.connect("activate", show); app.run()
else:
    gi.require_version("Gtk", "3.0"); from gi.repository import Gtk
    win = Gtk.Window(); box = Gtk.VBox(homogeneous=True); button = Gtk.Button(label="Go"); button.get_style_context().add_class("suggested-action")
    box.add(button); box.add(Gtk.Label(label="")); win.add(box); win.show_all(); Gtk.main()
