package com.ngtv.neodroid.nvim

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Test

class NvimNeodroidOptionsTest {
    @Test
    fun `option notifications publish new frames`() {
        val actor = NvimStateActor()
        val initial = actor.state.value

        actor.setNeodroidOption("neodroid_smooth_scroll", false)

        val updated = actor.state.value
        assertNotNull(updated)
        assertEquals(false, updated.neodroidOptions.smoothScroll)
        assert(updated.generation != initial.generation)

        actor.setNeodroidOption("neodroid_smooth_scroll", null)
        assertEquals(null, actor.state.value.neodroidOptions.smoothScroll)
    }
}
