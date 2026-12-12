# mojo-utils

Little helpers for poking at Ruby from IRB or Pry.

Mojo started as a way to debug work codebases without adding anything to them: it loads from `~/.irbrc` or `~/.pryrc`, never from an application's Gemfile. It's a personal toolkit, shared in case it's useful to someone else. It tracks current releases of its dependencies and drops older Rubies soon after a new major version settles, so expect breaking changes. It requires Ruby 3.4 or newer.

## Installation

Mojo isn't on RubyGems yet, so build it from a checkout:

```sh
git clone git@github.com:softwaremojo/mojo-utils.git
cd mojo-utils
gem build mojo.gemspec
gem install mojo-utils-*.gem
```

The gem is called `mojo-utils`; the library is `mojo`.

## Setup

Require the console from your REPL's startup file:

```ruby
# ~/.irbrc or ~/.pryrc
require 'mojo/console'
```

That extends the REPL's main object with the console helpers below, installs a prompt and turns on [Amazing Print](https://github.com/amazing-print/amazing_print). Require plain `mojo` instead to get only the core extensions (`shout`, `tap_if`, `interesting_methods`, `wrap` and `ThreadPool`), without the prompt or console helpers.

In a Bundler-managed console, such as `rails console`, Mojo isn't part of the application's bundle, so your startup file has to reach outside the bundle to load it.

### The prompt

The prompt shows the Ruby, working directory, context, time and input counter on every line, so you can tell at a glance which project and Ruby a session belongs to. Its separators and Ruby glyph come from [Powerline](https://github.com/powerline/fonts) and [Nerd Fonts](https://www.nerdfonts.com), so your terminal needs a patched font to render them.

### A Pry print hook

From Pry, `shout` returns `Mojo::DevNull` instead of the value it printed, so a print hook can skip echoing the same value a second time. The same hook can show Active Record results with `table`:

```ruby
# ~/.pryrc
old_print = Pry.config.print

Pry.config.print = proc do |output, value, pry|
  next if value == Mojo::DevNull

  rows =
    if defined?(ActiveRecord::Base)
      case value
      when ActiveRecord::Base then [value]
      when ActiveRecord::Relation, ActiveRecord::Result then value
      end
    end

  rows ? Mojo.top_level.table(rows) : old_print.call(output, value, pry)
end
```

## Debugging

### `shout`

Prints a value in a box with its class and the file, line and method that shouted it. Debug output stands out in a noisy log or test run, and the footer tells you where to find the call and remove it later.

```ruby
def load_order
  { id: 42, items: [{ sku: 'TEA-1', qty: 2 }, { sku: 'MUG-3', qty: 1 }] }.shout
end
```

```
┏━ Hash < Object ━━━━━━━━━━━━━━━━━━━━━━━━━┓
┃                                         ┃
┃  {                                      ┃
┃    id: 42,                              ┃
┃    items: [                             ┃
┃      {                                  ┃
┃        sku: "TEA-1",                    ┃
┃        qty: 2                           ┃
┃      },                                 ┃
┃      {                                  ┃
┃        sku: "MUG-3",                    ┃
┃        qty: 1                           ┃
┃      }                                  ┃
┃    ]                                    ┃
┃  }                                      ┃
┃                                         ┃
┗━ app/orders.rb ━ 5 ━ Object#load_order ━┛
```

Outside Pry it returns the value, so it can go in the middle of an expression:

```ruby
total = order.items.shout.sum(&:price)
```

Pass extra arguments to add them to the title, or a block to shout its result instead: `user.shout('after save') { it.attributes }`.

### `tap_if` and `tap_unless`

Yield the receiver when a condition holds (or doesn't), then return the receiver either way, so a side effect can sit in a method chain without changing its result:

```ruby
order.tap_if(:overdue?) { log_overdue(it) }.fulfil!
response.tap_unless(-> { success? }) { it.shout }
```

The condition can be a value, a predicate name (sent with `try`, so a missing method counts as false) or a proc evaluated against the receiver. With no argument, the receiver's own truthiness decides.

### `interesting_methods`

Lists the methods an object adds beyond `Object` and `Module`, sorted, to answer "what can I call on this?" without paging through hundreds of inherited methods. `im` is the short form.

```ruby
User.im
user.im
```

### `wrap`, `before`, `after` and `around`

Wrap existing methods in a block, to trace or patch code you don't own without editing it. They work on instance methods, class methods and module functions, and a method can be wrapped more than once; each wrap stacks on the last.

```ruby
Order.wrap(:total) do |original, args, block, order|
  original.call(*args, &block).tap { puts "total for #{order.id}: #{it}" }
end

PaymentGateway.before(:charge) do |gateway, method, args, _block|
  puts "#{method} #{args.inspect}"
end
```

`before` and `after` run the block alongside the method without changing its result. `around` takes `before:` and `after:` flags to do both.

## Console helpers

These come with `mojo/console`.

### `table`

Prints records as a Markdown table, ready to paste into an issue or a pull request:

```ruby
table User.limit(2), fields: %i[id name city]
```

```
| id | name | city   |
|----|------|--------|
| 1  | Ada  | London |
| 2  | 雪   | 東京   |
```

It takes models, relations, SQL result rows or hashes. Columns come from `fields:`, or else from the first row. Wide characters keep the columns aligned, and control characters are escaped so a value can't break the layout.

### `describe_table`

Summarises a table's schema as the database reports it, not as `schema.rb` records it, so constraints added outside migrations and drift between environments both show up:

```ruby
describe_table :orders
```

```
Table: orders
Primary key: id

Columns
| name    | type    | nullable | default |
|---------|---------|----------|---------|
| id      | INTEGER | false    |         |
| user_id | INTEGER | false    |         |
| total   | INTEGER | false    | 0       |

Indexes
| name                    | columns | unique | where |
|-------------------------|---------|--------|-------|
| index_orders_on_user_id | user_id | false  |       |

Check constraints
| name               | expression |
|--------------------|------------|
| total_non_negative | total >= 0 |

Unique constraints
Not supported by this adapter.

Foreign keys
| name | columns | references | target_columns | on_update | on_delete |
|------|---------|------------|----------------|-----------|-----------|
|      | user_id | users      | id             |           | cascade   |
```

A section the adapter can't report says so instead of "None.", so a missing listing is never mistaken for a table without constraints. Pass `connection:` to inspect a database other than Active Record's default.

### Timing

`quick` runs a block 100 times (or `quick(1_000) { ... }`) under `Benchmark.bmbm`, whose rehearsal pass keeps warm-up from skewing the result. `timer { ... }` times a single run, for slow blocks or ones with side effects.

### Everything else

- `install(lib, gem = lib)` requires a library, installing its gem first if needed, so you can pull in a profiler without editing a Gemfile. Under Bundler the freshly installed gem may still be unloadable.
- `paste` returns the macOS clipboard's text, for working with something copied from a browser or a log.
- `Mojo::ThreadPool.new(5)` fans out slow, IO-bound work: `pool.call { fetch(id) }` for each job, then `pool.shutdown` to wait for them.

### Rails

When Rails is loaded, the console also gets:

- `sql(query)` runs raw SQL and returns its rows.
- `log_to_stdout`, `original_logging` and `logging_off` redirect, restore or silence Rails and Active Record logging, for seeing the SQL each line runs.
- `Model.truncate` empties a model's table and resets its ids. It uses PostgreSQL's `TRUNCATE ... RESTART IDENTITY CASCADE`, which also empties every table that references this one, so keep it to development data.

## Development

```sh
bundle install
bundle exec rake
```

`rake` runs RuboCop and the test suite. CI runs both on the minimum supported Ruby and the current major version, and builds the gem.

## Credits

`Mojo::Wrapper` was inspired by Erik Veenstra's [Ruby Monitor-Functions](http://www.erikveen.dds.nl/monitorfunctions/) (Meta-Meta-Programming in Ruby). No code is shared.

## License

MIT.
