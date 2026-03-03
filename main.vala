public class Main : Gtk.Application {
    const int MAX_DIGITS = 8;
    int reg_a = 0;
    int reg_b = 0;
    int reg_c = 0;
    Operation? operation = null;
    Gtk.Label display_label = null;

    enum Operation {
        ADD,
        SUB,
        MUL,
        DIV,
    }

    int count_digits(int number) {
        if (number == 0) return 1;
        var count = 0;
        while (number.abs() > 0) {
            count += 1;
            number /= 10;
        }
        return count;
    }

    string big_markup(string text) {
        return "<span font='Monospace 28'>%s</span>".printf(text);
    }

    Gtk.Label make_big_label(string text) {
        var label = new Gtk.Label(null);
        label.set_markup(big_markup(text));
        return label;
    }

    Gtk.Button make_big_button(string text) {
        var button = new Gtk.Button();
        button.child = make_big_label(text);
        return button;
    }

    Gtk.Button make_digit_button(int digit) {
        assert(0 <= digit && digit < 10);
        var button = make_big_button(digit.to_string());
        button.clicked.connect(() => {
            if (count_digits(reg_a) < MAX_DIGITS) {
                reg_a = reg_a*10 + digit;
                display_label.set_markup(big_markup(reg_a.to_string()));
            }
        });
        return button;
    }

    Gtk.Button make_reset_button() {
        var button = make_big_button("C");
        button.clicked.connect(() => {
            reg_a = 0;
            reg_b = 0;
            reg_c = 0;
            operation = null;
            display_label.set_markup(big_markup("0"));
        });
        return button;
    }

    Gtk.Button make_op_button(string text, Operation op) {
        var button = make_big_button(text);
        button.clicked.connect(() => {
            operation = op;
            reg_c = reg_b;
            reg_b = reg_a;
            reg_a = 0;
        });
        return button;
    }

    Gtk.Button make_equals_button() {
        var button = make_big_button("=");
        button.clicked.connect(() => {
            if (operation != null) {
                reg_c = reg_b;
                reg_b = reg_a;
                reg_a = 0;

                switch (operation) {
                    case ADD: reg_c += reg_b; break;
                    case SUB: reg_c -= reg_b; break;
                    case MUL: reg_c *= reg_b; break;
                    case DIV: reg_c /= reg_b; break;
                }

                display_label.set_markup(big_markup(reg_c.to_string()));
            }
        });
        return button;
    }

    public override void activate() {
        var win   = new Gtk.ApplicationWindow(this);
        var grid  = new Gtk.Grid();
        display_label = make_big_label("0");
        display_label.xalign = 1.0f;
        grid.attach(display_label, 0, 0, 4);
        for (int row = 0; row < 3; ++row) {
            for (int col = 0; col < 3; ++col) {
                var digit = (3 - row - 1)*3 + col + 1;
                grid.attach(make_digit_button(digit), col, row + 1);
            }
        }

        grid.attach(make_reset_button(),      0, 4);
        grid.attach(make_digit_button(0),     1, 4);
        grid.attach(make_equals_button(),     2, 4);
        grid.attach(make_op_button("/", DIV), 3, 1);
        grid.attach(make_op_button("*", MUL), 3, 2);
        grid.attach(make_op_button("-", SUB), 3, 3);
        grid.attach(make_op_button("+", ADD), 3, 4);

        win.set_title("Calculator");
        win.child = grid;
        win.present();
    }

    public static int main(string[] args) {
        var app = new Main();
        return app.run(args);
    }
}
