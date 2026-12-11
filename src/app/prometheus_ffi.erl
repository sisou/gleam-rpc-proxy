-module(prometheus_ffi).

-export([create_counter/4, increment_counter/4, create_histogram/5,
         observe_histogram/4]).

create_counter(Registry, Name, Help, Labels) ->
    wrap(fun() ->
        prometheus_counter:new([{registry, Registry}, {name, Name},
                                {help, Help}, {labels, Labels}])
    end).

increment_counter(Registry, Name, LabelValues, Value) ->
    wrap(fun() -> prometheus_counter:inc(Registry, Name, LabelValues, Value) end).

create_histogram(Registry, Name, Help, Labels, Buckets) ->
    wrap(fun() ->
        prometheus_histogram:new([{registry, Registry}, {name, Name},
                                  {help, Help}, {labels, Labels},
                                  {buckets, Buckets}])
    end).

observe_histogram(Registry, Name, LabelValues, Value) ->
    wrap(fun() ->
        prometheus_histogram:observe(Registry, Name, LabelValues, Value)
    end).

wrap(F) ->
    try F() of
        _ -> {ok, nil}
    catch
        _:Reason -> {error, Reason}
    end.
