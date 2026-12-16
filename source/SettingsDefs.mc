import Toybox.Lang;

// The list of settings editable in the on-watch menu. Ids match properties.xml.
class SettingsDefs {
    static function all() as Array<Dictionary> {
        return [
        { :id => "goal", :title => Rez.Strings.Goal, :min => 500, :max => 6000, :step => 100, :unit => " ml" },
        { :id => "amount1", :title => Rez.Strings.Amount1, :min => 50, :max => 1000, :step => 50, :unit => " ml" },
        { :id => "amount2", :title => Rez.Strings.Amount2, :min => 50, :max => 1000, :step => 50, :unit => " ml" },
        { :id => "amount3", :title => Rez.Strings.Amount3, :min => 50, :max => 1000, :step => 50, :unit => " ml" },
        { :id => "amount4", :title => Rez.Strings.Amount4, :min => 50, :max => 1000, :step => 50, :unit => " ml" },
        { :id => "defaultAmount", :title => Rez.Strings.DefaultAmount, :min => 50, :max => 1000, :step => 50, :unit => " ml" },
        { :id => "intervalMin", :title => Rez.Strings.Interval, :min => 5, :max => 240, :step => 5, :unit => " min" },
        { :id => "startHour", :title => Rez.Strings.StartHour, :min => 0, :max => 23, :step => 1, :unit => " h" },
        { :id => "endHour", :title => Rez.Strings.EndHour, :min => 1, :max => 24, :step => 1, :unit => " h" }
        ] as Array<Dictionary>;
    }
}
