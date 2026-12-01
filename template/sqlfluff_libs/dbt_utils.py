"""SQLFluff stubs: any dbt_utils.<macro>(...) renders as a placeholder name.

SQLFluff's jinja templater does not load dbt package macros (decision record
0004 in the template repo). Add a module like this one for each other package
whose macros models call.
"""


def __getattr__(name):
    def stub(*args, **kwargs):
        return f"dbt_utils_{name}"

    return stub
