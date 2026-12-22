from app.rate_limit import RateLimiter


def test_allows_up_to_the_limit_then_blocks():
    now = [0.0]
    limiter = RateLimiter(per_minute=3, clock=lambda: now[0])

    assert [limiter.allow("a") for _ in range(4)] == [True, True, True, False]


def test_each_client_has_its_own_budget():
    limiter = RateLimiter(per_minute=1, clock=lambda: 0.0)

    assert limiter.allow("a") is True
    assert limiter.allow("b") is True
    assert limiter.allow("a") is False


def test_budget_refills_over_time():
    now = [0.0]
    limiter = RateLimiter(per_minute=2, clock=lambda: now[0])
    limiter.allow("a")
    limiter.allow("a")
    assert limiter.allow("a") is False

    now[0] = 30.0  # half a minute refills one request

    assert limiter.allow("a") is True
    assert limiter.allow("a") is False


def test_forgets_old_clients_beyond_the_cap():
    limiter = RateLimiter(per_minute=1, clock=lambda: 0.0, max_clients=2)
    limiter.allow("a")
    limiter.allow("b")
    limiter.allow("c")

    assert limiter.allow("a") is True
